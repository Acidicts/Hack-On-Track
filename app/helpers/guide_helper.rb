require "nokogiri"

module GuideHelper
  def guide_page_title(guide, fallback)
    title = guide.intro.to_s[/\A\s*#[ \t]+(.+?)[ \t]*#*[ \t]*$/, 1]
    title.presence || fallback.to_s.humanize
  end

  def render_guide_intro(guide)
    text = guide.intro.to_s.sub(/\A\s*#[ \t]+.+?[ \t]*#*[ \t]*(?:\r?\n|\z)/, "")
    markdown(text)
  end

  def guide_summary(guide)
    fragment = Nokogiri::HTML::DocumentFragment.parse(render_guide_intro(guide))
    fragment.at_css("p")&.text.to_s.strip
  end

  def guide_chapter_anchor(section, index)
    "chapter-#{index + 1}-#{section.name.parameterize}"
  end

  def guide_chapter_number(index)
    format("%02d", index + 1)
  end

  def render_guide_section(section, index)
    fragment = Nokogiri::HTML::DocumentFragment.parse(markdown(section.body))

    outline = fragment.css("h2, h3").each_with_index.map do |heading, heading_index|
      title = heading.text.strip
      step_number = title[/\AStep\s+(\d+)\s*·\s*/, 1]
      label = step_number ? title.sub(/\AStep\s+\d+\s*·\s*/, "") : title
      slug = title.parameterize.presence || "section"
      anchor = "#{guide_chapter_anchor(section, index)}-#{slug}-#{heading_index + 1}"
      heading["id"] = anchor
      {
        level: heading.name == "h3" ? 2 : 1,
        title: label,
        number: step_number ? step_number.to_i : heading_index + 1,
        anchor: anchor
      }
    end

    first = fragment.element_children.first
    if first&.name == "p" && first.children.length == 1 && first.element_children.first&.name == "em"
      first["class"] = "guide-chapter-status"
    end

    fragment.css("input[type='checkbox']").each do |checkbox|
      item = checkbox.parent
      item["class"] = [ item["class"], "guide-task" ].compact.join(" ")
      list = item.parent
      if list&.name == "ul" && !list["class"].to_s.split.include?("guide-tasklist")
        list["class"] = [ list["class"], "guide-tasklist" ].compact.join(" ")
      end
      label = item.text.strip
      checkbox["aria-label"] = label if label.present?
    end

    fragment.css("pre > code").each do |code|
      language = code["class"].to_s[/language-([\w-]+)/, 1]
      code.parent["data-language"] = language if language.present?

      wrap_shell_prompts(code)
    end

    [ fragment.to_html.html_safe, outline ]
  end

  def markdown(text)
    Commonmarker.to_html(text.to_s, options: { render: { unsafe: true }, extension: { tasklist: true } }).html_safe
  end

  def wrap_shell_prompts(code)
    lines = code.text.split("\n", -1)
    code.inner_html = ""

    lines.each_with_index do |line, index|
      code.add_child(Nokogiri::XML::Text.new("\n", code.document)) if index.positive?

      if (prompt = line[/\A\$\s?/])
        span = Nokogiri::XML::Node.new("span", code.document)
        span["class"] = "guide-prompt"
        span.content = prompt
        code.add_child(span)
        code.add_child(Nokogiri::XML::Text.new(line[prompt.length..], code.document))
      else
        code.add_child(Nokogiri::XML::Text.new(line, code.document))
      end
    end
  end
end
