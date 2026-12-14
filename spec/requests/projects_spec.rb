require 'rails_helper'

RSpec.describe "Projects", type: :request do
  describe "GET /projects" do
    it "redirects to home when not logged in" do
      get projects_path
      expect(response).to redirect_to(home_path)
    end
  end

  describe "GET /projects/new" do
    it "redirects to home when not logged in" do
      get new_project_path
      expect(response).to redirect_to(home_path)
    end
  end
end
