require "rails_helper"
require "tmpdir"

RSpec.describe Guide do
  describe "#initialize" do
    it "splits the intro and sections at section markers" do
      source = <<~MARKDOWN
        # Build your first Rails app

        Intro copy.

        ## Setup

        First body.

        ## Routes & controllers

        Second body.
      MARKDOWN

      guide = described_class.new(source)

      expect(guide.intro).to eq("# Build your first Rails app\n\nIntro copy.")
      expect(guide.sections.map(&:name)).to eq([ "Setup", "Routes & controllers" ])
      expect(guide.sections.map(&:body)).to eq([ "First body.", "Second body." ])
    end

    it "parses a guide-level meta block into symbol-keyed metadata and strips it from the content" do
      source = <<~MARKDOWN
        ```meta
        {
          "difficulty": "beginner",
          "tags": ["ruby", "rails"]
        }
        ```

        # Make a Blog

        Intro copy.

        ## Setup

        Body.
      MARKDOWN

      guide = described_class.new(source)

      expect(guide.metadata).to eq({ difficulty: "beginner", tags: [ "ruby", "rails" ] })
      expect(guide.intro).to eq("# Make a Blog\n\nIntro copy.")
      expect(guide.sections.first.body).to eq("Body.")
    end

    it "accepts surrounding whitespace and Windows line endings on markers" do
      guide = described_class.new("Intro\r\n## Setup \t\r\nBody\r\n")

      expect(guide.sections.first.name).to eq("Setup")
      expect(guide.sections.first.body).to eq("Body")
    end
  end

  describe ".find" do
    it "loads an allowlisted guide from app/assets/guides" do
      guide = described_class.find("blog")

      expect(guide.name).to eq("blog")
      expect(guide.sections.map(&:name)).to eq([
                                                 "Getting Ruby",
        "Installing Rails",
        "Making the Rails App",
        "Creating Posts",
        "Building the Pages",
        "Adding Comments",
        "Logging In",
        "Make it Pretty",
        "Make it Your Own"
                                               ])
      expect(guide.step_count).to eq(33)
    end

    it "raises NotFound for a guide outside the allowlist" do
      expect { described_class.find("../blog") }.to raise_error(Guide::NotFound)
    end

    it "raises NotFound when the guide file is missing" do
      Dir.mktmpdir do |dir|
        stub_const("Guide::DIR", Pathname.new(dir))

        expect { described_class.find("blog") }.to raise_error(Guide::NotFound)
      end
    end
  end
end
