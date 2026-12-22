# Keeps sessions in step with SoundCloud. SoundCloud has no webhooks for new
# uploads or reposts, so pages that list sessions call `enqueue_if_due`: when
# the last check is older than INTERVAL, the import runs in the background and
# the next page load shows anything new. That is at most a few SoundCloud
# requests every INTERVAL, however busy the site is.
class SoundcloudSyncJob < ApplicationJob
  INTERVAL = 15.minutes
  CACHE_KEY = "soundcloud_sync/last_started_at".freeze

  # Not `write(unless_exist: true, expires_in:)`: the file and memory stores
  # keep refusing that write while an expired entry is still stored.
  def self.enqueue_if_due
    return unless Rails.configuration.x.soundcloud_auto_sync

    last_started_at = Rails.cache.read(CACHE_KEY)
    return if last_started_at && last_started_at > INTERVAL.ago

    Rails.cache.write(CACHE_KEY, Time.current)
    perform_later
  end

  def perform
    result = SoundcloudImporter.new.call
    Rails.logger.info("[SoundcloudSyncJob] #{result[:created]} added, #{result[:updated]} updated, #{result[:removed]} removed")
  rescue SoundcloudImporter::Error => e
    Rails.logger.warn("[SoundcloudSyncJob] skipped: #{e.message}")
  end
end
