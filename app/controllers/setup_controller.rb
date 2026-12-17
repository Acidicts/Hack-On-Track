require "net/http"
require "json"
require "securerandom"

class SetupController < ApplicationController
  rate_limit to: 10, within: 3.minutes, only: %i[hackatime_start hackatime_callback]

  HACKATIME_AUTHORIZE_URL = "https://hackatime.hackclub.com/oauth/authorize"
  HACKATIME_TOKEN_URL = "https://hackatime.hackclub.com/oauth/token"
  HACKATIME_SCOPES = "profile read"

  before_action :require_login
  before_action :require_setup_needed

  def hackatime
  end

  def hackatime_start
    if hackatime_client_id.blank? || hackatime_client_secret.blank?
      redirect_to setup_path, alert: "Hackatime is not configured."
      return
    end

    state = SecureRandom.hex(24)
    session[:hackatime_oauth_state] = state

    query = {
      client_id: hackatime_client_id,
      redirect_uri: hackatime_auth_callback_url,
      response_type: "code",
      scope: HACKATIME_SCOPES,
      state: state
    }.to_query

    redirect_to "#{HACKATIME_AUTHORIZE_URL}?#{query}", allow_other_host: true
  end

  def hackatime_callback
    if params[:error].present?
      redirect_to setup_path, alert: "Hackatime connection failed: #{params[:error_description].presence || params[:error].to_s.humanize}."
      return
    end

    expected_state = session.delete(:hackatime_oauth_state)
    provided_state = params[:state].to_s
    valid_state = expected_state.present? &&
      provided_state.bytesize == expected_state.bytesize &&
      ActiveSupport::SecurityUtils.secure_compare(expected_state, provided_state)

    unless valid_state
      redirect_to setup_path, alert: "Hackatime connection failed: invalid state."
      return
    end

    code = params[:code].to_s
    if code.blank?
      redirect_to setup_path, alert: "Hackatime connection failed: missing authorization code."
      return
    end

    token_data = exchange_code_for_token(code)
    access_token = token_data["access_token"].to_s

    if access_token.blank?
      redirect_to setup_path, alert: "Hackatime connection failed: no access token returned."
      return
    end

    current_user.update!(hackatime_token: access_token)
    redirect_to dashboard_path, notice: "Hackatime connected."
  rescue StandardError, Timeout::Error => e
    Rails.logger.error("Hackatime auth failed: #{e.class}: #{e.message}")
    redirect_to setup_path, alert: "Could not connect Hackatime."
  end

  private

  def hackatime_client_id
    ENV["HACKATIME_CLIENT_ID"]
  end

  def hackatime_client_secret
    ENV["HACKATIME_SECRET"] || ENV["HACKATIME_CLIENT_SECRET"]
  end

  def exchange_code_for_token(code)
    uri = URI(HACKATIME_TOKEN_URL)
    request = Net::HTTP::Post.new(uri)
    request["Accept"] = "application/json"
    request.set_form_data(
      client_id: hackatime_client_id,
      client_secret: hackatime_client_secret,
      code: code.to_s,
      redirect_uri: hackatime_auth_callback_url,
      grant_type: "authorization_code"
    )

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

  def require_setup_needed
    unless !hackatime_tokened?
      redirect_to dashboard_path, alert: "You are already setup."
    end
  end
end
