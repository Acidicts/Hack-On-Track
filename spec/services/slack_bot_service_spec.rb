require "rails_helper"

RSpec.describe SlackBotService do
  let(:client) { double("Slack client") }
  let(:profile) do
    {
      image_72: "https://avatars.slack-edge.com/avatar.png",
      display_name: "Test User"
    }
  end

  before do
    allow(Slack::Web::Client).to receive(:new).and_return(client)
    allow(client).to receive(:users_info).and_return({ user: { profile: profile } })
    allow(Rails).to receive(:cache).and_return(ActiveSupport::Cache::MemoryStore.new)
  end

  it "configures request timeouts and disables retries" do
    described_class.new(token: "xoxb-test")

    expect(Slack::Web::Client).to have_received(:new).with(
      token: "xoxb-test",
      timeout: 5,
      open_timeout: 3,
      default_max_retries: 0
    )
  end

  it "caches Slack profile lookups" do
    service = described_class.new(token: "xoxb-test")

    2.times { expect(service.get_pfp_image("U123")).to eq("https://avatars.slack-edge.com/avatar.png") }
    2.times { expect(service.get_display_name("U123")).to eq("Test User") }

    expect(client).to have_received(:users_info).once
  end
end
