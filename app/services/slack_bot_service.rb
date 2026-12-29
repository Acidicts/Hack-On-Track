# frozen_string_literal: true

require "slack-ruby-client"

class SlackBotService
  CACHE_TTL = 1.hour
  OPEN_TIMEOUT = 3
  REQUEST_TIMEOUT = 5

  def self.get_pfp_image(slack_id)
    new.get_pfp_image(slack_id)
  end

  def get_username(slack_id)
    new.get_display_name(slack_id)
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
    if @token.present?
      @client = ::Slack::Web::Client.new(
        token: @token,
        timeout: REQUEST_TIMEOUT,
        open_timeout: OPEN_TIMEOUT,
        default_max_retries: 0
      )
    end
  end

  def get_pfp_image(slack_id)
    slack_id = self.class.normalize_slack_id(slack_id)
    return if slack_id.blank? || @client.nil?

    profile = fetch_cached_profile(slack_id)
    return unless profile

    profile[:image_original].presence ||
      profile[:image_512].presence ||
      profile[:image_192].presence ||
      profile[:image_72].presence
  end

  def get_display_name(slack_id)
    slack_id = self.class.normalize_slack_id(slack_id)
    return if slack_id.blank? || @client.nil?

    profile = fetch_cached_profile(slack_id)
    return unless profile

    profile[:display_name_normalized].presence ||
      profile[:display_name].presence ||
      profile[:real_name_normalized].presence ||
      profile[:real_name].presence
  end

  private

  def fetch_cached_profile(slack_id)
    Rails.cache.fetch("slack_bot:profile:#{slack_id}", expires_in: CACHE_TTL) do
      fetch_profile_rescuing_errors(slack_id)
    end
  end

  def fetch_profile_rescuing_errors(slack_id)
    fetch_profile(slack_id)
  rescue StandardError => e
    Rails.logger.warn("Slack profile lookup failed: #{e.class}: #{e.message}")
    nil
  end

  def fetch_profile(slack_id)
    response = @client.users_info(user: slack_id)
    response.dig(:user, :profile)
  rescue ::Slack::Web::Api::Errors::SlackError
    response = @client.users_profile_get(user: slack_id)
    response[:profile]
  end
end
