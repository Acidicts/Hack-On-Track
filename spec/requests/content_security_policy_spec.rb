require "rails_helper"

RSpec.describe "Content Security Policy", type: :request do
  it "sends a nonced CSP that matches the rendered inline script" do
    get home_path

    expect(response).to have_http_status(:success)
    csp = response.headers["Content-Security-Policy"]
    nonce = csp[/'nonce-([^']+)'/, 1]

    expect(csp).to include("script-src 'self' 'nonce-")
    expect(nonce).to be_present
    expect(response.body).to include(%(nonce="#{nonce}"))
  end
end
