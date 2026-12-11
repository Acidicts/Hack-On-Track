# frozen_string_literal: true

require "slack-ruby-client"

class SlackBotService
  def self.get_pfp_image(slack_id)
    new.get_pfp_image(slack_id)
  end

  def self.get_display_name(slack_id)
    new.get_display_name(slack_id)
  end

  def self.normalize_slack_id(value)
    value = value.slack_id if value.is_a?(User)
    value.to_s.strip
  end

  def initialize(token: ENV["SLACK_BOT_OAUTH_TOKEN"])
    @token = token.to_s.strip
    @client = ::Slack::Web::Client.new(token: @token) if @token.present?
  end

  def get_pfp_image(slack_id)
    slack_id = self.class.normalize_slack_id(slack_id)
    return if slack_id.blank? || @client.nil?

    profile = fetch_profile(slack_id)
    return unless profile

    profile[:image_original].presence ||
      profile[:image_512].presence ||
      profile[:image_192].presence ||
      profile[:image_72].presence
  rescue StandardError => e
    Rails.logger.warn("Slack avatar lookup failed: #{e.class}: #{e.message}")
    nil
  end

  def get_display_name(slack_id)
    slack_id = self.class.normalize_slack_id(slack_id)
    return if slack_id.blank? || @client.nil?

    profile = fetch_profile(slack_id)
    return unless profile

    profile[:display_name_normalized].presence ||
      profile[:display_name].presence ||
      profile[:real_name_normalized].presence ||
      profile[:real_name].presence
  rescue StandardError => e
    Rails.logger.warn("Slack display name lookup failed: #{e.class}: #{e.message}")
    nil
  end

  private

  def fetch_profile(slack_id)
    response = @client.users_info(user: slack_id)
    response.dig(:user, :profile)
  rescue ::Slack::Web::Api::Errors::SlackError
    response = @client.users_profile_get(user: slack_id)
    response[:profile]
  end
end
