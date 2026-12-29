require "rails_helper"

RSpec.describe SessionsController, type: :controller do
  describe "#safe_redirect_path" do
    subject(:controller) { described_class.new }

    def safe_redirect_path(path)
      controller.send(:safe_redirect_path, path)
    end

    it "allows local paths" do
      expect(safe_redirect_path("/projects/1?tab=logs")).to eq("/projects/1?tab=logs")
    end

    it "rejects blank values" do
      expect(safe_redirect_path(nil)).to be_nil
      expect(safe_redirect_path("")).to be_nil
    end

    it "rejects external and protocol-relative URLs" do
      expect(safe_redirect_path("https://evil.example")).to be_nil
      expect(safe_redirect_path("//evil.example")).to be_nil
      expect(safe_redirect_path("///evil.example")).to be_nil
    end

    it "rejects backslashes and encoded backslashes" do
      expect(safe_redirect_path("/\\evil.example")).to be_nil
      expect(safe_redirect_path("/%5Cevil.example")).to be_nil
    end

    it "rejects encoded protocol-relative paths" do
      expect(safe_redirect_path("/%2F%2Fevil.example")).to be_nil
    end

    it "rejects control characters" do
      expect(safe_redirect_path("/\t/evil.example")).to be_nil
      expect(safe_redirect_path("/\r\nLocation: https://evil.example")).to be_nil
    end
  end

  describe "GET #create" do
    before do
      session[:hack_club_oauth_state] = "state"
      allow(controller).to receive(:exchange_code_for_token).and_return({ "access_token" => "token" })
      allow(controller).to receive(:fetch_identity).and_return(
        { "id" => "ident!1", "verification_status" => verification_status }
      )
    end

    context "when the identity is not verified" do
      let(:verification_status) { "pending" }

      it "signs the user in" do
        get :create, params: { state: "state", code: "code" }

        expect(response).to redirect_to(home_path)
        expect(flash[:notice]).to include("Signed in")
        expect(session[:user_id]).to be_present
      end
    end

    context "when the identity is verified" do
      let(:verification_status) { "verified" }
      let(:user) { instance_double(User, id: 42, display_name: "Test User") }

      it "signs the user in" do
        allow(User).to receive(:from_hack_club_identity).and_return(user)

        get :create, params: { state: "state", code: "code" }

        expect(response).to redirect_to(home_path)
        expect(session[:user_id]).to eq(42)
      end
    end
  end
end
