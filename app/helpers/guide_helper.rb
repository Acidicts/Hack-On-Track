module GuideHelper
  def render_guide(guide: "")
    doc = Guide.find(guide)
    sections = doc.sections.map do |s|
      content_tag(:section, id: s.name.parameterize) do
        content_tag(:h2, s.name) + markdown(s.body)
      end
    end
    safe_join([ markdown(doc.intro), *sections ])
  end

  private

  def markdown(text)
    Commonmarker.to_html(text).html_safe
  end
end
