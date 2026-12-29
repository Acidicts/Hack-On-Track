require "rails_helper"

RSpec.describe User, type: :model do
  describe "#set_referred_by" do
    let(:referrer) { create(:user) }
    let(:service) { instance_double(SlackBotService, add_to_channel: true) }

    before do
      allow(SlackBotService).to receive(:new).and_return(service)
    end

    it "records the referrer and invites the user to the Slack channel" do
      user = create(:user, slack_id: "U123")

      user.set_referred_by(referrer)

      expect(user.reload.referred_by).to eq(referrer)
      expect(service).to have_received(:add_to_channel).with(slack_id: "U123")
    end

    it "keeps the referral when the Slack invite raises" do
      allow(service).to receive(:add_to_channel).and_raise(Faraday::TimeoutError.new("timed out"))
      user = create(:user, slack_id: "U123")

      expect { user.set_referred_by(referrer) }.not_to raise_error
      expect(user.reload.referred_by).to eq(referrer)
    end

    it "does not change an existing referrer" do
      original = create(:user)
      user = create(:user, referred_by: original)

      user.set_referred_by(referrer)

      expect(user.reload.referred_by).to eq(original)
      expect(service).not_to have_received(:add_to_channel)
    end

    it "does not refer a user to themselves" do
      user = create(:user)

      user.set_referred_by(user)

      expect(user.reload.referred_by).to be_nil
      expect(service).not_to have_received(:add_to_channel)
    end
  end
end
