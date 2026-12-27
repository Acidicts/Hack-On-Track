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

  def guide_chapter_anchor(section, index)
    "chapter-#{index + 1}-#{section.name.parameterize}"
  end

  def guide_chapter_number(index)
    format("%02d", index + 1)
  end

  def render_guide_section(section, index)
    fragment = Nokogiri::HTML::DocumentFragment.parse(markdown(section.body))

    outline = fragment.css("h2, h3").each_with_index.map do |heading, heading_index|
      slug = heading.text.parameterize.presence || "section"
      anchor = "#{guide_chapter_anchor(section, index)}-#{slug}-#{heading_index + 1}"
      heading["id"] = anchor
      {
        level: heading.name == "h3" ? 2 : 1,
        title: heading.text,
        anchor: anchor
      }
    end

    fragment.css("pre > code").each do |code|
      language = code["class"].to_s[/language-([\w-]+)/, 1]
      code.parent["data-language"] = language if language.present?
    end

    [ fragment.to_html.html_safe, outline ]
  end

  def markdown(text)
    Commonmarker.to_html(text.to_s).html_safe
  end
end
