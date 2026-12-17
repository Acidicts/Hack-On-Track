require "rails_helper"

RSpec.describe "Project form", type: :request do
  let(:user) do
    User.create!(
      hack_club_id: "project-form-spec-#{SecureRandom.hex(4)}",
      email: "project-form-spec@example.com"
    )
  end

  before do
    allow_any_instance_of(ApplicationController).to receive(:current_user).and_return(user)
  end

  it "renders inline scripts with CSP nonces" do
    get new_project_path

    expect(response).to have_http_status(:success)
    csp = response.headers["Content-Security-Policy"]
    nonce = csp[/'nonce-([^']+)'/, 1]

    expect(nonce).to be_present
    expect(response.body.scan(%(nonce="#{nonce}")).size).to be >= 2
  end
end
