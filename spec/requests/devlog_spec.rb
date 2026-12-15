require 'rails_helper'

RSpec.describe "Devlogs", type: :request do
  describe "GET /create" do
    it "returns http success" do
      get "/devlog/create"
      expect(response).to have_http_status(:success)
    end
  end

  describe "GET /update" do
    it "returns http success" do
      get "/devlog/update"
      expect(response).to have_http_status(:success)
    end
  end

end
