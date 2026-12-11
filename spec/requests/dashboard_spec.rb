require 'rails_helper'

RSpec.describe "Dashboards", type: :request do
  describe "GET /index" do
    it "redirects to home when not logged in" do
      get "/dashboard/index"
      expect(response).to redirect_to(home_path)
    end
  end
end
