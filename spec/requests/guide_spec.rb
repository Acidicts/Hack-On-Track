require "rails_helper"

RSpec.describe "Guides", type: :request do
  let(:user) { create(:user) }

  before do
    allow_any_instance_of(ApplicationController).to receive(:current_user).and_return(user)
  end

  describe "GET /guides" do
    it "lists allowlisted guides" do
      get guides_path

      expect(response).to have_http_status(:success)
      expect(response.body).to include("Getting started")
      expect(response.body).to include(guide_path("getting_started"))
    end
  end

  describe "GET /guides/:id" do
    it "renders the guide with chapter tags built from its markdown sections" do
      get guide_path("getting_started")

      expect(response).to have_http_status(:success)
      expect(response.body).to include("Build your first Rails app")
      expect(response.body).to include("Chapters")
      expect(response.body).to include("chapter-1-setup")
      expect(response.body).to include("Routes &amp; controllers")
      expect(response.body).to include("Ship it")
      expect(response.body).to include("Step 1 · Install Ruby and Rails")
      expect(response.body).to include('data-language="bash"')
      expect(response.body).to include("In this chapter")
    end

    it "redirects visitors who are not signed in" do
      allow_any_instance_of(ApplicationController).to receive(:current_user).and_return(nil)

      get guide_path("getting_started")

      expect(response).to redirect_to(home_path)
      expect(flash[:alert]).to eq("Please sign in first.")
    end
  end
end
