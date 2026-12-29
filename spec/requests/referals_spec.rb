require 'rails_helper'

RSpec.describe "Referrals", type: :request do
  describe "GET /referrals" do
    it "redirects to Hack Club auth when not logged in" do
      get referrals_path

      expect(response).to redirect_to(hack_club_auth_path(redirect_path: referrals_path))
    end

    context "when logged in" do
      let(:current_user) { create(:user, name: "Current User") }

      before do
        allow_any_instance_of(ApplicationController).to receive(:current_user).and_return(current_user)
      end

      it "shows the top 5 referrers, current user placement, and referral link" do
        referrers = (1..6).map do |rank|
          referrer = create(:user, name: "Referrer #{rank}")
          rank.times do |i|
            referred = create(:user, name: "Referred #{rank}-#{i}", referred_by: referrer)
            project = create(:project, user: referred)
            create(:ship, project: project, status: :approved)
          end
          referrer
        end

        get referrals_path

        expect(response).to have_http_status(:success)
        expect(response.body).to include("Referrer 6")
        expect(response.body).to include("Referrer 2")
        expect(response.body).not_to include("Referrer 1")
        expect(response.body).to include("#7")
        expect(response.body).to include("http://www.example.com/referrals/#{current_user.referral_id}")
      end

      it "does not shift ranks for users with no referrals" do
        referred = create(:user, referred_by: current_user)
        project = create(:project, user: referred)
        create(:ship, project: project, status: :approved)
        create(:user, name: "Unrelated One")
        create(:user, name: "Unrelated Two")

        get referrals_path

        expect(response).to have_http_status(:success)
        expect(response.body).to include("#1")
      end

      it "ranks the current user first when nobody has referrals" do
        get referrals_path

        expect(response).to have_http_status(:success)
        expect(response.body).to include("No referrals yet")
        expect(response.body).to include("#1")
      end

      it "only counts referrals whose referred user has an approved ship" do
        referred = create(:user, name: "Pending Friend", referred_by: current_user)
        project = create(:project, user: referred)
        create(:ship, project: project, status: :pending)

        get referrals_path

        expect(response).to have_http_status(:success)
        expect(response.body).to include("No referrals yet")
        expect(response.body).to include("0 referrals with a shipped project")
        expect(response.body).to include("1 referral pending — referrals become valid once your friend ships a project.")
      end
    end
  end

  describe "GET /referrals/:referral_id" do
    it "redirects to Hack Club auth when not logged in" do
      get "/referrals/some-referral-id"

      expect(response).to redirect_to(hack_club_auth_path(redirect_path: "/referrals/some-referral-id"))
    end

    it "sets the referrer and redirects to the dashboard" do
      referrer = create(:user)
      referred = create(:user)
      allow_any_instance_of(ApplicationController).to receive(:current_user).and_return(referred)

      get "/referrals/#{referrer.referral_id}"

      expect(response).to redirect_to(dashboard_path)
      expect(referred.reload.referred_by).to eq(referrer)
    end

    it "redirects with an alert for an unknown referral id" do
      referred = create(:user)
      allow_any_instance_of(ApplicationController).to receive(:current_user).and_return(referred)

      get "/referrals/not-a-real-id"

      expect(response).to redirect_to(dashboard_path)
      expect(flash[:alert]).to eq("That referral link isn't valid.")
      expect(referred.reload.referred_by).to be_nil
    end

    it "does not let a user refer themselves" do
      user = create(:user)
      allow_any_instance_of(ApplicationController).to receive(:current_user).and_return(user)

      get "/referrals/#{user.referral_id}"

      expect(response).to redirect_to(dashboard_path)
      expect(flash[:notice]).to eq("You can't refer yourself.")
      expect(user.reload.referred_by).to be_nil
    end

    it "keeps the original referrer when the user was already referred" do
      original_referrer = create(:user)
      other_referrer = create(:user)
      referred = create(:user, referred_by: original_referrer)
      allow_any_instance_of(ApplicationController).to receive(:current_user).and_return(referred)

      get "/referrals/#{other_referrer.referral_id}"

      expect(response).to redirect_to(dashboard_path)
      expect(referred.reload.referred_by).to eq(original_referrer)
    end
  end
end
