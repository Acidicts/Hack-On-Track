require 'rails_helper'

RSpec.describe "Setups", type: :request do
  describe "GET /setup/hackatime" do
    it "redirects to home when not logged in" do
      get "/setup/hackatime"
      expect(response).to redirect_to(home_path)
    end
  end

  describe "Hackatime OAuth" do
    let(:user) { create(:user) }

    before do
      allow_any_instance_of(ApplicationController).to receive(:current_user).and_return(user)
      allow(ENV).to receive(:[]).and_call_original
      allow(ENV).to receive(:[]).with("HACKATIME_CLIENT_ID").and_return("client-id")
      allow(ENV).to receive(:[]).with("HACKATIME_SECRET").and_return("client-secret")
    end

    def start_oauth
      post hackatime_auth_path
      uri = URI.parse(response.location)
      Rack::Utils.parse_query(uri.query).fetch("state")
    end

    it "rejects a callback with an invalid state" do
      start_oauth

      expect {
        get hackatime_auth_callback_path(state: "invalid-state", code: "auth-code")
      }.not_to change { user.reload.hackatime_token }

      expect(response).to redirect_to(setup_path)
      expect(flash[:alert]).to include("invalid state")
    end

    it "consumes the state after a callback attempt" do
      state = start_oauth

      get hackatime_auth_callback_path(state: state)
      expect(response).to redirect_to(setup_path)
      expect(flash[:alert]).to include("missing authorization code")

      get hackatime_auth_callback_path(state: state, code: "auth-code")
      expect(response).to redirect_to(setup_path)
      expect(flash[:alert]).to include("invalid state")
    end

    it "rejects a callback without an authorization code" do
      state = start_oauth

      expect {
        get hackatime_auth_callback_path(state: state)
      }.not_to change { user.reload.hackatime_token }

      expect(response).to redirect_to(setup_path)
      expect(flash[:alert]).to include("missing authorization code")
    end

    it "stores the access token for a valid callback" do
      state = start_oauth
      allow_any_instance_of(SetupController).to receive(:exchange_code_for_token)
        .with("auth-code")
        .and_return({ "access_token" => "ht-token" })

      get hackatime_auth_callback_path(state: state, code: "auth-code")

      expect(user.reload.hackatime_token).to eq("ht-token")
      expect(response).to redirect_to(dashboard_path)
      expect(flash[:notice]).to eq("Hackatime connected.")
    end

    it "rejects a token response without an access token" do
      state = start_oauth
      allow_any_instance_of(SetupController).to receive(:exchange_code_for_token)
        .and_return({ "access_token" => "" })

      expect {
        get hackatime_auth_callback_path(state: state, code: "auth-code")
      }.not_to change { user.reload.hackatime_token }

      expect(response).to redirect_to(setup_path)
      expect(flash[:alert]).to include("no access token")
    end

    it "handles token exchange failures" do
      state = start_oauth
      allow_any_instance_of(SetupController).to receive(:exchange_code_for_token)
        .and_raise(StandardError, "boom")

      expect {
        get hackatime_auth_callback_path(state: state, code: "auth-code")
      }.not_to change { user.reload.hackatime_token }

      expect(response).to redirect_to(setup_path)
      expect(flash[:alert]).to eq("Could not connect Hackatime.")
    end

    it "redirects already-connected users away from the callback" do
      user.update!(hackatime_token: "existing-token")

      get hackatime_auth_callback_path(state: "state", code: "auth-code")

      expect(response).to redirect_to(dashboard_path)
      expect(flash[:alert]).to eq("You are already setup.")
    end
  end
end
