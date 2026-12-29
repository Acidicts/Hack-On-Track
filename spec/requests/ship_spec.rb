require "rails_helper"

RSpec.describe "Project shipping", type: :request do
  let(:user) { create(:user, :verified) }
  let!(:project) { create(:project, user: user) }

  before do
    allow_any_instance_of(ApplicationController).to receive(:current_user).and_return(user)
    allow(ENV).to receive(:[]).and_call_original
    allow(ENV).to receive(:[]).with("SHIPS_ENABLED").and_return("true")
  end

  context "when the project is shippable" do
    let!(:devlog) { create(:devlog, project: project, seconds: 20.minutes.to_i) }

    it "creates a ship and attaches unshipped devlogs" do
      expect {
        post ship_project_path(project), params: { ship: { name: "Launch", description: "First release" } }
      }.to change(Ship, :count).by(1)

      expect(response).to redirect_to(project_path(project))
      expect(flash[:notice]).to eq("Successfully Shipped")

      ship = project.ships.last
      expect(ship.name).to eq("Launch")
      expect(ship.description).to eq("First release")
      expect(ship.devlogs).to contain_exactly(devlog)
    end

    it "rejects a blank ship name and description" do
      expect {
        post ship_project_path(project), params: { ship: { name: " ", description: " " } }
      }.not_to change(Ship, :count)

      expect(response).to redirect_to(project_path(project))
      expect(flash[:alert]).to include("Could not ship")
    end

    it "rejects a missing ship payload" do
      expect {
        post ship_project_path(project)
      }.not_to change(Ship, :count)

      expect(response).to redirect_to(project_path(project))
      expect(flash[:alert]).to include("Could not ship")
    end

    it "rejects oversized ship fields" do
      expect {
        post ship_project_path(project), params: {
          ship: { name: "a" * 121, description: "b" * 5_001 }
        }
      }.not_to change(Ship, :count)

      expect(response).to redirect_to(project_path(project))
      expect(flash[:alert]).to include("Could not ship")
    end
  end

  it "pauses shipping when ships are disabled" do
    allow(ENV).to receive(:[]).with("SHIPS_ENABLED").and_return("false")

    expect {
      post ship_project_path(project), params: { ship: { name: "Launch", description: "First release" } }
    }.not_to change(Ship, :count)

    expect(response).to redirect_to(project_path(project))
    expect(flash[:alert]).to include("paused")
  end

  it "redirects with the unmet requirements when the project is not shippable" do
    expect {
      post ship_project_path(project), params: { ship: { name: "Launch", description: "First release" } }
    }.not_to change(Ship, :count)

    expect(response).to redirect_to(project_path(project))
    expect(flash[:alert]).to include("Cannot ship yet")
  end

  it "does not allow shipping another user's project" do
    other_user = create(:user)
    allow_any_instance_of(ApplicationController).to receive(:current_user).and_return(other_user)
    create(:devlog, project: project, seconds: 20.minutes.to_i)

    expect {
      post ship_project_path(project), params: { ship: { name: "Launch", description: "First release" } }
    }.not_to change(Ship, :count)

    expect(response).to have_http_status(:not_found)
  end
end
