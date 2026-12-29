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
    allow(client).to receive(:users_profile_get).and_return({ profile: profile })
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

  it "strips surrounding quotes from the token" do
    described_class.new(token: '"xoxb-test"')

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

    expect(client).to have_received(:users_profile_get).once
  end

  it "falls back to users_info when users_profile_get raises" do
    allow(client).to receive(:users_profile_get).and_raise(Slack::Web::Api::Errors::SlackError.new("nope"))
    service = described_class.new(token: "xoxb-test")

    expect(service.get_display_name("U123")).to eq("Test User")
    expect(client).to have_received(:users_info).once
  end

  it "does not cache failed lookups" do
    attempts = 0
    allow(client).to receive(:users_profile_get) do
      attempts += 1
      raise Slack::Web::Api::Errors::SlackError.new("nope") if attempts == 1
      { profile: profile }
    end
    allow(client).to receive(:users_info).and_raise(Slack::Web::Api::Errors::SlackError.new("nope"))
    service = described_class.new(token: "xoxb-test")

    expect(service.get_display_name("U123")).to be_nil
    expect(service.get_display_name("U123")).to eq("Test User")
  end

  describe "channel membership" do
    let(:service) { described_class.new(token: "xoxb-test", default_channel_id: "C123") }

    def slack_error(code)
      error = Slack::Web::Api::Errors::SlackError.new(code)
      allow(error).to receive(:error).and_return(code)
      error
    end

    it "returns true when the user is a channel member" do
      allow(client).to receive(:conversations_members)
        .and_return(double(members: [ "U123" ], response_metadata: nil))

      expect(service.in_channel?("U123")).to be(true)
      expect(client).to have_received(:conversations_members).with(channel: "C123", limit: 1000)
    end

    it "paginates channel members using the next cursor" do
      allow(client).to receive(:conversations_members)
        .with(channel: "C123", limit: 1000, cursor: "page2")
        .and_return(double(members: [ "U123" ], response_metadata: nil))
      allow(client).to receive(:conversations_members)
        .with(channel: "C123", limit: 1000)
        .and_return(double(members: [ "U999" ], response_metadata: double(next_cursor: "page2")))

      expect(service.in_channel?("U123")).to be(true)
    end

    it "invites the user to the channel when not a member" do
      allow(client).to receive(:conversations_members)
        .and_return(double(members: [], response_metadata: nil))
      allow(client).to receive(:conversations_invite)

      expect(service.add_to_channel(slack_id: "U123")).to be(true)
      expect(client).to have_received(:conversations_invite).with(channel: "C123", users: "U123")
    end

    it "does not invite a user who is already in the channel" do
      allow(client).to receive(:conversations_members)
        .and_return(double(members: [ "U123" ], response_metadata: nil))
      allow(client).to receive(:conversations_invite)

      expect(service.add_to_channel(slack_id: "U123")).to be(true)
      expect(client).not_to have_received(:conversations_invite)
    end

    it "returns false when slack_id is blank" do
      expect(service.add_to_channel(slack_id: "")).to be(false)
    end

    it "returns false when no channel is configured" do
      service = described_class.new(token: "xoxb-test", default_channel_id: nil)

      expect(service.add_to_channel(slack_id: "U123")).to be(false)
    end

    it "treats already_in_channel invite errors as success" do
      allow(client).to receive(:conversations_members)
        .and_return(double(members: [], response_metadata: nil))
      allow(client).to receive(:conversations_invite).and_raise(slack_error("already_in_channel"))

      expect(service.add_to_channel(slack_id: "U123")).to be(true)
    end

    it "returns false on other Slack invite errors" do
      allow(client).to receive(:conversations_members)
        .and_return(double(members: [], response_metadata: nil))
      allow(client).to receive(:conversations_invite).and_raise(slack_error("missing_scope"))

      expect(service.add_to_channel(slack_id: "U123")).to be(false)
    end

    it "returns false when the Slack request times out" do
      allow(client).to receive(:conversations_members)
        .and_raise(Faraday::TimeoutError.new("timed out"))

      expect(service.in_channel?("U123")).to be(false)
    end

    it "returns false when a Slack invite request times out" do
      allow(client).to receive(:conversations_members)
        .and_return(double(members: [], response_metadata: nil))
      allow(client).to receive(:conversations_invite)
        .and_raise(Faraday::TimeoutError.new("timed out"))

      expect(service.add_to_channel(slack_id: "U123")).to be(false)
    end

    it "resolves user slack_id, token, and channel from class methods" do
      allow(client).to receive(:conversations_members)
        .and_return(double(members: [], response_metadata: nil))
      allow(client).to receive(:conversations_invite)
      user = build_stubbed(:user, slack_id: "U123")

      expect(described_class.add_to_channel(user, token: "xoxb-class", default_channel_id: "C999")).to be(true)
      expect(Slack::Web::Client).to have_received(:new).with(hash_including(token: "xoxb-class"))
      expect(client).to have_received(:conversations_invite).with(channel: "C999", users: "U123")
    end

    it "checks membership from class method" do
      allow(client).to receive(:conversations_members)
        .and_return(double(members: [ "U123" ], response_metadata: nil))

      expect(described_class.in_channel?("U123", token: "xoxb-class", default_channel_id: "C999")).to be(true)
      expect(client).to have_received(:conversations_members).with(channel: "C999", limit: 1000)
    end
  end
end
