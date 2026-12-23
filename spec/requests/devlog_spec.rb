require 'rails_helper'

RSpec.describe "Devlogs", type: :request do
  describe "POST /devlogs" do
    it "redirects to home when not logged in" do
      post devlogs_path
      expect(response).to redirect_to(home_path)
    end
  end

  describe "PATCH /devlogs/:id" do
    it "redirects to home when not logged in" do
      patch devlog_path(1)
      expect(response).to redirect_to(home_path)
    end
  end

  describe "DELETE /devlogs/:id" do
    it "redirects to home when not logged in" do
      delete devlog_path(1)
      expect(response).to redirect_to(home_path)
    end
  end

  context "when logged in" do
    let(:user) { create(:user) }
    let!(:project) { create(:project, user: user) }
    let!(:hackatime_project) { create(:hackatime_project, user: user, name: "editor", seconds: 30.minutes.to_i) }

    before do
      allow_any_instance_of(ApplicationController).to receive(:current_user).and_return(user)
      ProjectHackatimeProject.create!(project: project, hackatime_project: hackatime_project)
    end

    describe "POST /devlogs" do
      it "creates a devlog for the user's project" do
        expect {
          post devlogs_path, params: {
            project_id: project.id,
            devlog: { title: "Progress", description: "Built the thing" }
          }
        }.to change(Devlog, :count).by(1)

        expect(response).to redirect_to(project_path(project))
        expect(flash[:notice]).to eq("Devlog Created")
        expect(project.devlogs.last.seconds).to eq(30.minutes.to_i)
      end

      it "does not create a devlog for another user's project" do
        other_user = create(:user)
        allow_any_instance_of(ApplicationController).to receive(:current_user).and_return(other_user)

        expect {
          post devlogs_path, params: {
            project_id: project.id,
            devlog: { title: "Progress", description: "Built the thing" }
          }
        }.not_to change(Devlog, :count)

        expect(response).to have_http_status(:not_found)
      end

      it "rejects a devlog when there is not enough unlogged time" do
        hackatime_project.update!(seconds: 10.minutes.to_i)

        expect {
          post devlogs_path, params: {
            project_id: project.id,
            devlog: { title: "Progress", description: "Built the thing" }
          }
        }.not_to change(Devlog, :count)

        expect(response).to redirect_to(project_path(project))
        expect(flash[:alert]).to include("Not enough unlogged time")
      end

      it "rechecks unlogged time inside the project lock" do
        allow_any_instance_of(Project).to receive(:unlogged_time).and_return(30.minutes.to_i, 0)
        expect_any_instance_of(Project).to receive(:with_lock).and_call_original

        expect {
          post devlogs_path, params: {
            project_id: project.id,
            devlog: { title: "Progress", description: "Built the thing" }
          }
        }.not_to change(Devlog, :count)

        expect(response).to redirect_to(project_path(project))
        expect(flash[:alert]).to be_present
      end
    end

    describe "shipped devlog mutation" do
      let!(:ship) { create(:ship, project: project, name: "Launch", description: "First release") }
      let!(:shipped_devlog) do
        create(:devlog, project: project, ship: ship, title: "Shipped", description: "Done")
      end

      it "does not update a shipped devlog" do
        patch devlog_path(shipped_devlog), params: {
          devlog: { title: "Changed", description: "Changed" }
        }

        expect(response).to redirect_to(project_path(project))
        expect(flash[:alert]).to include("cannot delete a shipped devlog")
        expect(shipped_devlog.reload.title).to eq("Shipped")
      end

      it "does not delete a shipped devlog" do
        expect {
          delete devlog_path(shipped_devlog)
        }.not_to change(Devlog, :count)

        expect(response).to redirect_to(project_path(project))
        expect(flash[:alert]).to include("cannot delete a shipped devlog")
      end
    end

    describe "unshipped devlog mutation" do
      let!(:devlog) { create(:devlog, project: project, title: "Draft", description: "WIP") }

      it "updates an unshipped devlog" do
        patch devlog_path(devlog), params: {
          devlog: { title: "Renamed", description: "Updated" }
        }

        expect(response).to redirect_to(project_path(project))
        expect(devlog.reload.title).to eq("Renamed")
      end

      it "deletes an unshipped devlog" do
        expect {
          delete devlog_path(devlog)
        }.to change(Devlog, :count).by(-1)

        expect(response).to redirect_to(project_path(project))
      end
    end
  end
end
