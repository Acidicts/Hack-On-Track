require "rails_helper"

RSpec.describe IconsHelper, type: :helper do
  describe "#stopwatch_icon" do
    it "renders an inline SVG using currentColor by default" do
      svg = helper.stopwatch_icon

      expect(svg).to include("<svg")
      expect(svg).to include('viewBox="0 0 24 24"')
      expect(svg).to include('stroke="currentColor"')
      expect(svg).to include('<circle cx="12" cy="13.5" r="7.5" />')
    end

    it "is decorative and hidden from assistive technology by default" do
      svg = helper.stopwatch_icon

      expect(svg).to include('aria-hidden="true"')
      expect(svg).to include('focusable="false"')
      expect(svg).not_to include("aria-label")
    end

    it "exposes an accessible name when a label is provided" do
      svg = helper.stopwatch_icon(label: "Time spent")

      expect(svg).to include('role="img"')
      expect(svg).to include('aria-label="Time spent"')
      expect(svg).to include("<title>Time spent</title>")
      expect(svg).not_to include("aria-hidden")
    end

    it "accepts size, color, and custom attributes" do
      svg = helper.stopwatch_icon(width: 32, height: 32, color: "#ff0000", class: "custom")

      expect(svg).to include('width="32"')
      expect(svg).to include('height="32"')
      expect(svg).to include('stroke="#ff0000"')
      expect(svg).to include('class="custom"')
    end
  end
end
