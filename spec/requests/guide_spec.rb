require "rails_helper"
require "nokogiri"

RSpec.describe "Guides", type: :request do
  let(:user) { create(:user) }

  before do
    allow_any_instance_of(ApplicationController).to receive(:current_user).and_return(user)
  end

  describe "GET /guides" do
    it "lists allowlisted guides" do
      get guides_path

      expect(response).to have_http_status(:success)
      expect(response.body).to include("Make a Blog")
      expect(response.body).to include("Learn to make a blog using ruby on rails")
      expect(response.body).to include('<b class="num">9</b>')
      expect(response.body).to include('<b class="num">33</b>')
      expect(response.body).to include("Start the guide")
      expect(response.body).to include(guide_path("blog"))
      expect(response.body).to include("#chapter-1-getting-ruby")
    end
  end

  describe "GET /guides/:id" do
    it "renders the guide with chapter tags built from its markdown sections" do
      get guide_path("blog")

      expect(response).to have_http_status(:success)
      expect(response.body).to include("Make a Blog")
      expect(response.body).to include("Guide chapters")
      expect(response.body).to include("chapter-1-getting-ruby")
      expect(response.body).to include("Installing Rails")
      expect(response.body).to include("Making the Rails App")
      expect(response.body).to include("Downloading Ruby")
      expect(response.body).to include('<span class="guide-prompt">$ </span>ruby --version')
      expect(response.body).to include("In this chapter")
    end

    it "resumes at the saved chapter and step" do
      anchor = "chapter-3-making-the-rails-app-make-the-app-1"
      GuideProgress.create!(user: user, guide_name: "blog", chapter_index: 2, step_anchor: anchor)

      get guide_path("blog")

      expect(response).to have_http_status(:success)
      expect(response.body).to include('data-guide-chapter-saved-chapter-value="2"')
      expect(response.body).to include(%(data-guide-chapter-saved-step-value="#{anchor}"))
      page = Nokogiri::HTML(response.body)
      expect(page.at_css("#guide-chapter-tab-2")["aria-current"]).to eq("true")
      expect(page.at_css("#chapter-3-making-the-rails-app")["class"]).to include("is-active")
    end

    it "falls back to the first chapter when the saved chapter is out of range" do
      GuideProgress.create!(user: user, guide_name: "blog", chapter_index: 99)

      get guide_path("blog")

      expect(response).to have_http_status(:success)
      expect(response.body).to include('data-guide-chapter-saved-chapter-value="0"')
      page = Nokogiri::HTML(response.body)
      expect(page.at_css("#guide-chapter-tab-0")["aria-current"]).to eq("true")
      expect(page.at_css("#chapter-1-getting-ruby")["class"]).to include("is-active")
    end

    it "renders a plain-English 404 for an unknown guide" do
      get guide_path("not-a-guide")

      expect(response).to have_http_status(:not_found)
      expect(response.body).to include("Guide not found")
      expect(response.body).to include("We couldn't find that guide")
    end

    it "redirects visitors who are not signed in" do
      allow_any_instance_of(ApplicationController).to receive(:current_user).and_return(nil)

      get guide_path("blog")

      expect(response).to redirect_to(home_path)
      expect(flash[:alert]).to eq("Please sign in first.")
    end
  end

  describe "PATCH /guides/:id/progress" do
    it "creates progress for the guide and returns no content" do
      patch progress_guide_path("blog"), params: {
        chapter: 1,
        step: "chapter-2-routes-controllers-step-4-add-a-route-1"
      }

      expect(response).to have_http_status(:no_content)
      progress = GuideProgress.find_by!(user: user, guide_name: "blog")
      expect(progress.chapter_index).to eq(1)
      expect(progress.step_anchor).to eq("chapter-2-routes-controllers-step-4-add-a-route-1")
    end

    it "updates existing progress and clears a blank step anchor" do
      GuideProgress.create!(user: user, guide_name: "blog", chapter_index: 0, step_anchor: "chapter-1-setup-1")

      patch progress_guide_path("blog"), params: { chapter: 2, step: "" }

      expect(response).to have_http_status(:no_content)
      progress = GuideProgress.find_by!(user: user, guide_name: "blog")
      expect(progress.chapter_index).to eq(2)
      expect(progress.step_anchor).to be_nil
    end

    it "returns 422 for non-numeric or out-of-range chapters" do
      [ "abc", "-1", "9" ].each do |chapter|
        patch progress_guide_path("blog"), params: { chapter: chapter }

        expect(response).to have_http_status(:unprocessable_content)
      end

      expect(GuideProgress.where(user: user, guide_name: "blog")).to be_empty
    end

    it "returns 422 for invalid step anchors" do
      [ "../x", "a" * 256 ].each do |step|
        patch progress_guide_path("blog"), params: { chapter: 0, step: step }

        expect(response).to have_http_status(:unprocessable_content)
      end

      expect(GuideProgress.where(user: user, guide_name: "blog")).to be_empty
    end

    it "returns 404 for an unknown guide" do
      patch progress_guide_path("not-a-guide"), params: { chapter: 0 }

      expect(response).to have_http_status(:not_found)
    end

    it "redirects visitors who are not signed in" do
      allow_any_instance_of(ApplicationController).to receive(:current_user).and_return(nil)

      patch progress_guide_path("blog"), params: { chapter: 0 }

      expect(response).to redirect_to(home_path)
      expect(flash[:alert]).to eq("Please sign in first.")
    end
  end
end
