require 'rails_helper'

RSpec.describe "Projects", type: :request do
  describe "GET /projects" do
    it "redirects to home when not logged in" do
      get projects_path
      expect(response).to redirect_to(home_path)
    end
  end

  describe "GET /projects while logged in" do
    before do
      user = User.create!(hack_club_id: "projects-spec-#{SecureRandom.hex(4)}", email: "projects-spec@example.com")
      create(:project, user: user, name: "Test Project", code_url: "https://github.com/example/test", playable_url: "")
      allow_any_instance_of(ApplicationController).to receive(:current_user).and_return(user)
    end

    it "renders the project list" do
      get projects_path
      expect(response).to have_http_status(:success)
    end
  end

  describe "GET /projects/new" do
    it "redirects to home when not logged in" do
      get new_project_path
      expect(response).to redirect_to(home_path)
    end
  end
end
