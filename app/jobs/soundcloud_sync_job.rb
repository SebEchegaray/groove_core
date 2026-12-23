# Keeps sessions in step with SoundCloud (GrooveCore and both founders).
# SoundCloud has no webhooks for new uploads or reposts, so pages that list
# sessions call `enqueue_if_due`: when the last check is older than INTERVAL,
# the import runs in the background and the next page load shows anything new.
# That is a handful of SoundCloud requests every INTERVAL, however busy the
# site is.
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
    SoundcloudImporter.sync_all.each do |label, result|
      if result.is_a?(Hash)
        Rails.logger.info("[SoundcloudSyncJob] #{label}: #{result[:created]} added, #{result[:updated]} updated, #{result[:removed]} removed")
      else
        Rails.logger.warn("[SoundcloudSyncJob] #{label} skipped: #{result}")
      end
    end
  end
end
