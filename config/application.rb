require_relative "boot"

require "rails/all"

# Require the gems listed in Gemfile, including any gems
# you've limited to :test, :development, or :production.
Bundler.require(*Rails.groups)

module GrooveCore
  class Application < Rails::Application
    # Initialize configuration defaults for originally generated Rails version.
    config.load_defaults 7.0

    # Configuration for the application, engines, and railties goes here.
    #
    # These settings can be overridden in specific environments using the files
    # in config/environments, which are processed later.
    #
    # config.time_zone = "Central Time (US & Canada)"
    # config.eager_load_paths << Rails.root.join("extras")

    # The bucket is private, so files are streamed through the app with
    # permanent public cache headers (browsers and any CDN cache them) instead
    # of redirecting to S3 URLs that expire after 5 minutes.
    config.active_storage.resolve_model_to_route = :rails_storage_proxy

    # Pick up new SoundCloud uploads and reposts while people browse the site
    # (see SoundcloudSyncJob). On in production; set SOUNDCLOUD_AUTO_SYNC=true
    # to try it locally, or =false to turn it off.
    config.x.soundcloud_auto_sync = ENV.fetch("SOUNDCLOUD_AUTO_SYNC", Rails.env.production?.to_s) == "true"
  end
end
