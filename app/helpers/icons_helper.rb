module IconsHelper
  def stopwatch_icon(width: 24, height: 24, color: "currentColor", label: nil, **options)
    attributes = {
      xmlns: "http://www.w3.org/2000/svg",
      viewBox: "0 0 24 24",
      width: width,
      height: height,
      fill: "none",
      stroke: color,
      "stroke-width" => 2,
      "stroke-linecap" => "round",
      "stroke-linejoin" => "round",
      class: "icon icon--stopwatch"
    }

    if label.present?
      attributes[:role] = "img"
      attributes[:aria] = { label: label }
    else
      attributes[:aria] = { hidden: "true" }
      attributes[:focusable] = "false"
    end

    attributes.merge!(options)

    tag.svg(**attributes) do
      parts = []
      parts << tag.title(label) if label.present?
      parts << tag.circle(cx: 12, cy: 13.5, r: 7.5)
      parts << tag.path(d: "M10 3h4")
      parts << tag.path(d: "M12 3v3")
      parts << tag.path(d: "M17.5 7 19 5.5")
      parts << tag.path(d: "M12 9.5v4l2.5 1.5")
      safe_join(parts)
    end
  end

  def info_icon(width: 24, height: 24, color: "currentColor", label: nil, **options)
    attributes = {
      xmlns: "http://www.w3.org/2000/svg",
      viewBox: "0 0 24 24",
      width: width,
      height: height,
      fill: "none",
      stroke: color,
      "stroke-width" => 2,
      "stroke-linecap" => "round",
      "stroke-linejoin" => "round",
      class: "icon icon--info"
    }

    if label.present?
      attributes[:role] = "img"
      attributes[:aria] = { label: label }
    else
      attributes[:aria] = { hidden: "true" }
      attributes[:focusable] = "false"
    end

    attributes.merge!(options)

    tag.svg(**attributes) do
      parts = []
      parts << tag.title(label) if label.present?
      parts << tag.circle(cx: 12, cy: 12, r: 10)
      parts << tag.path(d: "M12 11v6")
      parts << tag.path(d: "M12 7h.01")
      safe_join(parts)
    end
  end

  def pencil_icon(width: 16, height: 16, color: "currentColor", label: nil, **options)
    attributes = {
      xmlns: "http://www.w3.org/2000/svg", viewBox: "0 0 24 24",
      width: width, height: height, fill: "none", stroke: color,
      "stroke-width" => 2, "stroke-linecap" => "round", "stroke-linejoin" => "round",
      class: "icon icon--pencil"
    }

    if label.present?
      attributes[:role] = "img"
      attributes[:aria] = { label: label }
    else
      attributes[:aria] = { hidden: "true" }
      attributes[:focusable] = "false"
    end

    attributes.merge!(options)

    tag.svg(**attributes) do
      safe_join([
        (tag.title(label) if label.present?),
        tag.path(d: "M4 20h4L19 9a2.8 2.8 0 0 0-4-4L4 16z"),
        tag.path(d: "M13.5 6.5l4 4")
      ].compact)
    end
  end
end
