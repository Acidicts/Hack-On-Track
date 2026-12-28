require_relative "boot"

require "rails"
# Pick the frameworks you want:
require "active_model/railtie"
require "active_job/railtie"
require "active_record/railtie"
require "active_storage/engine"
require "action_controller/railtie"
# require "action_mailer/railtie"
# require "action_mailbox/engine"
# require "action_text/engine"
require "action_view/railtie"
require "action_cable/engine"
require "rails/test_unit/railtie"

# Require the gems listed in Gemfile, including any gems
# you've limited to :test, :development, or :production.
Bundler.require(*Rails.groups)

module BackOnTrack
  class Application < Rails::Application
    # Initialize configuration defaults for originally generated Rails version.
    config.load_defaults 8.1

    # Please, add to the `ignore` list any other `lib` subdirectories that do
    # not contain `.rb` files, or that should not be reloaded or eager loaded.
    # Common ones are `templates`, `generators`, or `middleware`, for example.
    config.autoload_lib(ignore: %w[assets tasks])

    config.hosts.concat(ENV.fetch("ALLOWED_HOSTS", "").split(",").map(&:strip).reject(&:empty?))

    # Store sessions server-side in Redis under a dedicated namespace so they
    # can be revoked independently of the application cache.
    config.x.session_cache = ActiveSupport::Cache::RedisCacheStore.new(
      url: ENV.fetch("REDIS_URL", "redis://localhost:6379/1"),
      namespace: ENV.fetch("REDIS_SESSION_NAMESPACE", "hack_on_track_sessions")
    )
    config.session_store :cache_store,
                         key: "_back_on_track_session",
                         cache: config.x.session_cache,
                         expire_after: 30.days

    config.active_record.encryption.primary_key = ENV["ACTIVE_RECORD_ENCRYPTION_PRIMARY_KEY"]
    config.active_record.encryption.deterministic_key = ENV["ACTIVE_RECORD_ENCRYPTION_DETERMINISTIC_KEY"]
    config.active_record.encryption.key_derivation_salt = ENV["ACTIVE_RECORD_ENCRYPTION_KEY_DERIVATION_SALT"]


    # Configuration for the application, engines, and railties goes here.
    #
    # These settings can be overridden in specific environments using the files
    # in config/environments, which are processed later.
    #
    # config.time_zone = "Central Time (US & Canada)"
    # config.eager_load_paths << Rails.root.join("extras")

    # Don't generate system test files.
    config.generators.system_tests = nil

    initializer "app.mission_control_jobs_auth", before: "mission_control-jobs.http_basic_auth" do |app|
      user = ENV["MISSION_CONTROL_HTTP_BASIC_AUTH_USER"].presence
      password = ENV["MISSION_CONTROL_HTTP_BASIC_AUTH_PASSWORD"].presence

      if user || password
        MissionControl::Jobs.http_basic_auth_user = user
        MissionControl::Jobs.http_basic_auth_password = password
      else
        begin
          creds = app.credentials
          MissionControl::Jobs.http_basic_auth_user = creds.dig(:mission_control, :http_basic_auth_user)
          MissionControl::Jobs.http_basic_auth_password = creds.dig(:mission_control, :http_basic_auth_password)
        rescue ActiveSupport::MessageEncryptor::InvalidMessage, ArgumentError, KeyError
          Rails.logger.warn("Mission Control Jobs credentials unavailable; skipping HTTP basic auth config")
          # Use empty strings so the gem's own initializer (which runs after this one)
          # doesn't re-read unreadable credentials via `||=`.
          MissionControl::Jobs.http_basic_auth_user = ""
          MissionControl::Jobs.http_basic_auth_password = ""
        end
      end
    end
  end
end
