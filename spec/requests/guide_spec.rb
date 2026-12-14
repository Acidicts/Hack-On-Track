require 'rails_helper'

RSpec.describe "Guides", type: :request do
  let(:user) do
    User.create!(
      hack_club_id: "guide-spec-#{SecureRandom.hex(4)}",
      email: "guide-spec@example.com",
      name: "Guide Spec User"
    )
  end

  before do
    allow_any_instance_of(ApplicationController).to receive(:current_user).and_return(user)
  end

  describe "GET /index" do
    it "returns http success" do
      get guides_path
      expect(response).to have_http_status(:success)
    end
  end

  describe "GET /show" do
    it "returns http success" do
      guide = create(:guide)

      get guide_path(guide)
      expect(response).to have_http_status(:success)
    end
  end
end
