# frozen_string_literal: true

require "slack-ruby-client"

class SlackBotService
  CACHE_TTL = 1.hour
  OPEN_TIMEOUT = 3
  REQUEST_TIMEOUT = 5
  PAGE_LIMIT = 1000

  def self.get_pfp_image(slack_id)
    new.get_pfp_image(slack_id)
  end

  def get_username(slack_id)
    new.get_display_name(slack_id)
  end

  def self.get_display_name(slack_id)
    new.get_display_name(slack_id)
  end

  def self.add_to_channel(user = nil, slack_id: nil, channel_id: nil, token: nil, default_channel_id: nil, **opts)
    user ||= opts[:user]
    raw = slack_id.presence || user
    resolved_slack_id = normalize_slack_id(raw)
    new(token: resolve_token(token), default_channel_id: resolve_channel(default_channel_id))
      .add_to_channel(slack_id: resolved_slack_id, channel_id: channel_id)
  end

  def self.in_channel?(slack_id, channel_id = nil, token: nil, default_channel_id: nil)
    new(token: resolve_token(token), default_channel_id: resolve_channel(default_channel_id))
      .in_channel?(slack_id, channel_id)
  end

  def self.resolve_token(token)
    token.presence || ENV["SLACK_BOT_OAUTH_TOKEN"].presence || ENV["SLACK_OAUTH_TOKEN"].presence
  end

  def self.resolve_channel(default_channel_id)
    default_channel_id.presence || ENV["SLACK_CHANNEL_ID"].presence
  end

  def add_referred
    User.where.not(referred_by_id: nil)
        .where.not(slack_id: [ nil, "" ])
        .find_each do |user|
      add_to_channel(slack_id: user.slack_id)
    end
  end

  private_class_method :resolve_token, :resolve_channel

  def self.normalize_slack_id(value)
    value = value.slack_id if value.is_a?(User)
    value.to_s.strip
  end

  def initialize(token: ENV["SLACK_BOT_OAUTH_TOKEN"].presence || ENV["SLACK_OAUTH_TOKEN"], default_channel_id: ENV["SLACK_CHANNEL_ID"], channel: nil)
    @token = token.to_s.strip.delete_prefix('"').delete_suffix('"').strip
    fallback = default_channel_id.presence || channel.presence
    @default_channel_id = fallback.to_s.strip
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

  def checks(channel = nil)
    channel ||= @default_channel_id
    if @token.blank? || @client.nil?
      Rails.logger.error("[SlackBot] Error SLACK_BOT_OAUTH_TOKEN missing")
      return false
    end
    if channel.blank?
      Rails.logger.warn("[SlackBot] Warn SLACK_CHANNEL_ID missing")
      return false
    end
    true
  end

  def in_channel?(slack_id, channel_id = nil)
    slack_id = self.class.normalize_slack_id(slack_id)
    channel = channel_id.presence || @default_channel_id

    if slack_id.blank?
      Rails.logger.warn("[SlackBot] skip member check: blank slack_id")
      return false
    end

    return false unless checks(channel)

    channel_member?(slack_id, channel)
  rescue Slack::Web::Api::Errors::SlackError => e
    case e.error
    when "is_archived", "channel_not_found"
      Rails.logger.warn("[SlackBot] check member failed (#{e.error}) for #{slack_id} -> #{channel}")
      false
    when "not_in_channel", "channel_not_joined"
      Rails.logger.error("[SlackBot] bot must join #{channel} first (#{e.error})")
      false
    else
      Rails.logger.error("[SlackBot] check member failed (#{e.error}) for #{slack_id}: #{e.message}")
      false
    end
  rescue Faraday::Error => e
    Rails.logger.error("[SlackBot] check member failed for #{slack_id} -> #{channel}: #{e.class}: #{e.message}")
    false
  end

  def add_to_channel(slack_id: nil, channel_id: nil, **opts)
    slack_id = self.class.normalize_slack_id(slack_id.presence || opts[:user])
    channel = channel_id.presence || @default_channel_id

    if slack_id.blank?
      Rails.logger.warn("[SlackBot] skip invite: blank slack_id")
      return false
    end

    return false unless checks(channel)
    return true if channel_member?(slack_id, channel)

    @client.conversations_invite(channel: channel, users: slack_id)
    Rails.logger.info("[SlackBot] invited #{slack_id} to channel (#{channel})")
    true
  rescue Slack::Web::Api::Errors::SlackError => e
    case e.error
    when "cant_invite_self", "is_archived", "channel_not_found", "user_not_found"
      Rails.logger.warn("[SlackBot] invite failed (#{e.error}) for #{slack_id} -> #{channel}")
      false
    when "already_in_channel"
      Rails.logger.info("[SlackBot] already in channel #{channel} for #{slack_id}")
      true
    when "not_in_channel", "channel_not_joined"
      Rails.logger.error("[SlackBot] bot must join #{channel} first (#{e.error})")
      false
    else
      Rails.logger.error("[SlackBot] invite failed (#{e.error}) for #{slack_id}: #{e.message}")
      false
    end
  rescue Faraday::Error => e
    Rails.logger.error("[SlackBot] invite failed for #{slack_id} -> #{channel}: #{e.class}: #{e.message}")
    false
  end

  private

  def channel_member?(slack_id, channel)
    cursor = nil
    loop do
      options = { channel: channel, limit: PAGE_LIMIT, cursor: cursor }.compact
      response = @client.conversations_members(**options)
      return true if Array(response.members).include?(slack_id)

      cursor = response.response_metadata&.next_cursor
      break if cursor.blank?
    end
    false
  end

  def fetch_cached_profile(slack_id)
    Rails.cache.fetch("slack_bot:profile:#{slack_id}", expires_in: CACHE_TTL, skip_nil: true) do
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
    response = @client.users_profile_get(user: slack_id)
    response[:profile]
  rescue ::Slack::Web::Api::Errors::SlackError
    response = @client.users_info(user: slack_id)
    response.dig(:user, :profile)
  end
end
