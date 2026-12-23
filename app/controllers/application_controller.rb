class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern unless Rails.env.test?

  helper_method :current_user, :logged_in?

  private

  def current_user
    return @current_user if defined?(@current_user)

    @current_user = User.find_by(id: session[:user_id]) if session[:user_id]
  end

  def logged_in?
    current_user.present?
  end

  def admin?
    return false unless logged_in?
    current_user&.admin?
  end

  def hackatime_tokened?
    current_user&.hackatime_token.present?
  end

  def require_login
    return if logged_in?

    redirect_to home_path, alert: "Please sign in first."
  end

  def require_admin
    return if admin?

    redirect_to home_path, alert: "You are not allowed to do this."
  end

  def require_setup
    unless logged_in?
      redirect_to home_path, alert: "Please sign in first."
      return
    end

    if current_user&.hackatime_token.present? && current_user&.token_expires_at.present? && current_user.token_expires_at < Time.current
      current_user.update!(hackatime_token: nil)
    end

    return if hackatime_tokened?

    redirect_to setup_path, alert: "Please setup Hackatime first."
  end
end
