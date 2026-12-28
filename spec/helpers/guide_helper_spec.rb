require "rails_helper"

RSpec.describe GuideHelper, type: :helper do
  let(:guide) do
    Guide.new(<<~MARKDOWN)
      # Build your first Rails app

      Take an idea from an empty folder to a running app.

      ## Setup
      Body.
    MARKDOWN
  end

  describe "#guide_page_title" do
    it "uses the first markdown heading as the guide title" do
      expect(helper.guide_page_title(guide, "getting_started")).to eq("Build your first Rails app")
    end

    it "falls back to the humanized guide name without a heading" do
      plain = Guide.new("Just an intro paragraph.")
      expect(helper.guide_page_title(plain, "getting_started")).to eq("Getting started")
    end
  end

  describe "#render_guide_intro" do
    it "renders the intro markdown without repeating the title heading" do
      html = helper.render_guide_intro(guide)

      expect(html).to include("<p>Take an idea from an empty folder")
      expect(html).not_to include("Build your first Rails app")
      expect(html).not_to include("<h1>")
    end
  end

  describe "#guide_summary" do
    it "returns the first intro paragraph as plain text" do
      expect(helper.guide_summary(guide)).to eq("Take an idea from an empty folder to a running app.")
    end
  end

  describe "#render_guide_section" do
    let(:section) do
      Guide::Section.new("Routes & controllers", <<~MARKDOWN)
        ### Step 4 · Add a route

        Edit routes.

        ```ruby
        root "welcome#index"
        ```

        ## Deep dive

        More detail.
      MARKDOWN
    end

    it "renders section markdown with heading anchors and an outline" do
      html, outline = helper.render_guide_section(section, 1)

      expect(outline.map { |heading| heading[:title] }).to eq([ "Add a route", "Deep dive" ])
      expect(outline.map { |heading| heading[:number] }).to eq([ 4, 2 ])
      expect(outline.map { |heading| heading[:level] }).to eq([ 2, 1 ])
      expect(outline.first[:anchor]).to eq("chapter-2-routes-controllers-step-4-add-a-route-1")
      expect(html).to include(%(id="#{outline.first[:anchor]}"))
      expect(html).to include('data-language="ruby"')
      expect(html).to include("<p>Edit routes.</p>")
    end

    it "returns an empty outline when the section has no headings" do
      html, outline = helper.render_guide_section(Guide::Section.new("Setup", "Plain body."), 0)

      expect(outline).to be_empty
      expect(html).to include("<p>Plain body.</p>")
    end

    it "marks task list items with classes and checkbox labels" do
      markdown = <<~MARKDOWN
        - [x] Working app and repo link
        - [ ] Screenshot uploaded
      MARKDOWN

      html, _outline = helper.render_guide_section(Guide::Section.new("Ship it", markdown), 4)

      expect(html).to include('class="guide-tasklist"')
      expect(html).to include('class="guide-task"')
      expect(html).to include('aria-label="Working app and repo link"')
      expect(html).to include('aria-label="Screenshot uploaded"')
    end

    it "keeps raw HTML tags such as button links" do
      markdown = %(<a href="/guides/blog#next" class="btn btn-primary">Next Step</a>)

      html, _outline = helper.render_guide_section(Guide::Section.new("Setup", markdown), 0)

      expect(html).to include(%(<a href="/guides/blog#next" class="btn btn-primary">Next Step</a>))
    end

    it "wraps shell prompts in non-selectable spans" do
      markdown = <<~MARKDOWN
        ```
        # Install dependencies
        $ bundle install
        $ rails server
        ```
      MARKDOWN

      html, _outline = helper.render_guide_section(Guide::Section.new("Setup", markdown), 0)

      expect(html).to include(%(<span class="guide-prompt">$ </span>bundle install))
      expect(html).to include(%(<span class="guide-prompt">$ </span>rails server))
      expect(html).to include("# Install dependencies")
    end

    it "styles a leading italic paragraph as a chapter status" do
      markdown = <<~MARKDOWN
        *Progress: 4 of 14 steps done*

        Body.
      MARKDOWN

      html, _outline = helper.render_guide_section(Guide::Section.new("Setup", markdown), 0)

      expect(html).to include('<p class="guide-chapter-status"><em>Progress: 4 of 14 steps done</em></p>')
    end
  end
end
