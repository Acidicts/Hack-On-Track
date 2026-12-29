# Be sure to restart your server when you modify this file.

# Define an application-wide content security policy.
# See the Securing Rails Applications Guide for more information:
# https://guides.rubyonrails.org/security.html#content-security-policy-header

Rails.application.configure do
  config.content_security_policy do |policy|
    policy.default_src :self
    policy.base_uri :self
    policy.font_src :self, :https, :data
    policy.form_action :self, "https://auth.hackclub.com", "https://hackatime.hackclub.com"
    policy.frame_ancestors :none
    policy.img_src :self, :https, :data
    policy.object_src :none
    policy.script_src :self
    policy.style_src :self, :https
    policy.worker_src :self
  end

  # Keep the nonce stable for the session so Turbo Drive navigations, which
  # keep the initial document's CSP while swapping in newly rendered inline
  # scripts, can still execute those scripts.
  config.content_security_policy_nonce_generator = ->(request) do
    request.session[:content_security_policy_nonce] ||= SecureRandom.base64(16)
  end
  config.content_security_policy_nonce_directives = %w[script-src]

  # Automatically add nonces to javascript_tag, javascript_include_tag, and
  # stylesheet_link_tag when the corresponding directive is nonced above.
  config.content_security_policy_nonce_auto = true
end
