require 'rails_helper'

RSpec.describe "Projects", type: :request do
  describe "GET /projects" do
    it "redirects to home when not logged in" do
      get projects_path
      expect(response).to redirect_to(home_path)
    end
  end

  describe "GET /projects while logged in" do
    let(:user) do
      User.create!(hack_club_id: "projects-spec-#{SecureRandom.hex(4)}", email: "projects-spec@example.com")
    end

    before do
      create(:project, user: user, name: "Test Project", code_url: "https://github.com/example/test", playable_url: "")
    end

    it "renders the project list" do
      get projects_path, headers: sign_in_headers(user)
      expect(response).to have_http_status(:success)
      expect(response.body).to include("Test Project")
    end
  end

  describe "GET /projects/:id" do
    let(:user) { create(:user) }

    before do
      allow_any_instance_of(ApplicationController).to receive(:current_user).and_return(user)
      allow_any_instance_of(SlackBotService).to receive(:get_pfp_image).and_return("https://example.com/pfp.png")
    end

    it "does not render optional links when URLs are blank" do
      project = create(:project, user: user, code_url: "", playable_url: "")

      get project_path(project)

      expect(response).to have_http_status(:success)
      expect(response.body).not_to include("Try Project")
      expect(response.body).not_to include("Source Code")
    end

    it "renders optional links when URLs are present" do
      project = create(:project, user: user, code_url: "https://example.com/code", playable_url: "https://example.com/demo")

      get project_path(project)

      expect(response).to have_http_status(:success)
      expect(response.body).to include("Try Project")
      expect(response.body).to include("Source Code")
    end
  end

  describe "GET /projects/new" do
    it "redirects to home when not logged in" do
      get new_project_path
      expect(response).to redirect_to(home_path)
    end
  end

  private

  def sign_in_headers(user)
    sid = SecureRandom.hex(16)
    key = Rails.application.config.session_options[:key]
    private_id = Rack::Session::SessionId.new(sid).private_id
    Rails.application.config.x.session_cache.write(
      "_session_id:#{private_id}",
      { "user_id" => user.id },
      expires_in: 30.days
    )
    { "Cookie" => "#{key}=#{sid}" }
  end
end
