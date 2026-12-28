require "net/http"
require "json"
require "securerandom"

class SessionsController < ApplicationController
  rate_limit to: 10, within: 3.minutes, only: %i[start create]

  HACK_CLUB_AUTHORIZE_URL = "https://auth.hackclub.com/oauth/authorize"
  HACK_CLUB_TOKEN_URL = "https://auth.hackclub.com/oauth/token"
  HACK_CLUB_ME_URL = "https://auth.hackclub.com/api/v1/me"
  HACK_CLUB_SCOPES = (
    %w[email name slack_id verification_status] +
    (Rails.env.production? ? %w[basic_info address phone birthdate] : [])
  ).join(" ")

  def start
    if hack_club_client_id.blank? || hack_club_client_secret.blank?
      redirect_to home_path, alert: "Hack Club login is not configured."
      return
    end

    state = SecureRandom.hex(24)
    session[:hack_club_oauth_state] = state
    session[:hack_club_oauth_redirect_path] = safe_redirect_path(params[:redirect_path])

    query = {
      client_id: hack_club_client_id,
      redirect_uri: hack_club_auth_callback_url,
      response_type: "code",
      scope: HACK_CLUB_SCOPES,
      state: state
    }.to_query

    unless ENV["RUNNING"] == "true"
      return redirect_to home_path, alert: "This YSWS is not running yet"
    end

    redirect_to "#{HACK_CLUB_AUTHORIZE_URL}?#{query}", allow_other_host: true
  end

  def create
    if params[:error].present?
      redirect_to home_path, alert: "Authentication failed: #{params[:error_description].presence || params[:error].to_s.humanize}."
      return
    end

    expected_state = session.delete(:hack_club_oauth_state)
    redirect_path = session.delete(:hack_club_oauth_redirect_path)
    provided_state = params[:state].to_s
    valid_state = expected_state.present? &&
      provided_state.bytesize == expected_state.bytesize &&
      ActiveSupport::SecurityUtils.secure_compare(expected_state, provided_state)

    unless valid_state
      redirect_to home_path, alert: "Authentication failed: invalid state."
      return
    end

    code = params[:code].to_s
    if code.blank?
      redirect_to home_path, alert: "Authentication failed: missing authorization code."
      return
    end

    token_data = exchange_code_for_token(code)
    access_token = token_data["access_token"].to_s
    if access_token.blank?
      raise "Token exchange did not return an access token"
    end

    identity = fetch_identity(access_token)

    unless identity["verification_status"] == "verified"
      Rails.logger.warn("Hack Club login rejected for unverified identity (verification_status=#{identity["verification_status"].inspect})")
      redirect_to home_path, alert: "Your Hack Club account must be verified to sign in."
      return
    end

    user = User.from_hack_club_identity(identity, token_data, access_token)

    reset_session
    session[:user_id] = user.id
    redirect_to(redirect_path.presence || home_path, notice: "Signed in as #{user.display_name}.")
  rescue StandardError, Timeout::Error => e
    Rails.logger.error("Hack Club auth login failed: #{e.class}: #{e.message}")
    redirect_to home_path, alert: "Could not sign you in."
  end

  def failure
    redirect_to home_path, alert: "Authentication failed: #{params[:message].to_s.humanize}."
  end

  def destroy
    reset_session
    redirect_to home_path, notice: "Signed out."
  end

  private

  def hack_club_client_id
    ENV["HACKCLUB_AUTH_CLIENT_ID"] || ENV["HACKLCUB_AUTH_CLIENT_ID"]
  end

  def hack_club_client_secret
    ENV["HACKCLUB_AUTH_SECRET"] || ENV["HACKCLUB_AUTH_CLIENT_SECRET"]
  end

  def safe_redirect_path(path)
    return nil if path.blank?

    path = path.to_s
    return nil unless path.start_with?("/") && !path.start_with?("//")
    return nil if path.include?("\\")
    return nil if path.match?(/[\x00-\x1f\x7f]/)

    decoded = URI::DEFAULT_PARSER.unescape(path)
    return nil if decoded.start_with?("//") || decoded.include?("\\") || decoded.match?(/[\x00-\x1f\x7f]/)

    path
  end

  def exchange_code_for_token(code)
    uri = URI(HACK_CLUB_TOKEN_URL)
    request = Net::HTTP::Post.new(uri)
    request["Content-Type"] = "application/json"
    request["Accept"] = "application/json"
    request.body = {
      client_id: hack_club_client_id,
      client_secret: hack_club_client_secret,
      redirect_uri: hack_club_auth_callback_url,
      code: code.to_s,
      grant_type: "authorization_code"
    }.to_json

    response = Net::HTTP.start(
      uri.hostname,
      uri.port,
      use_ssl: uri.scheme == "https",
      open_timeout: 5,
      read_timeout: 10
    ) do |http|
      http.request(request)
    end

    raise "Token exchange failed (#{response.code})" unless response.is_a?(Net::HTTPSuccess)

    JSON.parse(response.body)
  end

  def fetch_identity(access_token)
    uri = URI(HACK_CLUB_ME_URL)
    request = Net::HTTP::Get.new(uri)
    request["Authorization"] = "Bearer #{access_token}"
    request["Accept"] = "application/json"

    response = Net::HTTP.start(
      uri.hostname,
      uri.port,
      use_ssl: uri.scheme == "https",
      open_timeout: 5,
      read_timeout: 10
    ) do |http|
      http.request(request)
    end

    raise "Identity fetch failed (#{response.code})" unless response.is_a?(Net::HTTPSuccess)

    body = JSON.parse(response.body)
    body.fetch("identity")
  end
end
