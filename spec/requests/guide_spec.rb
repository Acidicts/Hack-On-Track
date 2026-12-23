require 'rails_helper'

RSpec.describe "Guides", type: :request do
  let(:user) { create(:user) }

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

  describe "admin guide actions" do
    context "as a regular user" do
      it "forbids creating a guide" do
        expect {
          post guides_path, params: { guide: { name: "Nope", description: "Nope" } }
        }.not_to change(Guide, :count)

        expect(response).to redirect_to(home_path)
        expect(flash[:alert]).to eq("You are not allowed to do this.")
      end

      it "forbids updating a guide" do
        guide = create(:guide, name: "Original")

        patch guide_path(guide), params: { guide: { name: "Changed" } }

        expect(response).to redirect_to(home_path)
        expect(flash[:alert]).to eq("You are not allowed to do this.")
        expect(guide.reload.name).to eq("Original")
      end

      it "forbids deleting a guide" do
        guide = create(:guide)

        expect {
          delete guide_path(guide)
        }.not_to change(Guide, :count)

        expect(response).to redirect_to(home_path)
        expect(flash[:alert]).to eq("You are not allowed to do this.")
      end

      it "forbids opening the new guide form" do
        get new_guide_path

        expect(response).to redirect_to(home_path)
        expect(flash[:alert]).to eq("You are not allowed to do this.")
      end
    end

    context "as an admin" do
      let(:user) { create(:user, role: :admin) }

      it "creates a guide" do
        expect {
          post guides_path, params: { guide: { name: "New Guide", description: "Body" } }
        }.to change(Guide, :count).by(1)

        guide = Guide.last
        expect(response).to redirect_to(guide_path(guide))
        expect(flash[:notice]).to eq("Guide was created.")
      end

      it "updates a guide" do
        guide = create(:guide, name: "Original")

        patch guide_path(guide), params: { guide: { name: "Updated" } }

        expect(response).to redirect_to(guide_path(guide))
        expect(flash[:notice]).to eq("Guide was updated.")
        expect(guide.reload.name).to eq("Updated")
      end

      it "deletes a guide" do
        guide = create(:guide)

        expect {
          delete guide_path(guide)
        }.to change(Guide, :count).by(-1)

        expect(response).to redirect_to(guides_path)
        expect(flash[:notice]).to eq("Guide was deleted.")
      end
    end
  end
end
