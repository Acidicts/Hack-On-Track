require 'rails_helper'

RSpec.describe "Dashboards", type: :request do
  describe "GET /dashboard" do
    it "redirects to home when not logged in" do
      get dashboard_path
      expect(response).to redirect_to(home_path)
    end
  end
end
