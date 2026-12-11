require 'rails_helper'

RSpec.describe "Setups", type: :request do
  describe "GET /setup/hackatime" do
    it "redirects to home when not logged in" do
      get "/setup/hackatime"
      expect(response).to redirect_to(home_path)
    end
  end
end
