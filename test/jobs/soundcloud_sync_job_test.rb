require "test_helper"
require "minitest/mock"

class SoundcloudSyncJobTest < ActiveJob::TestCase
  setup do
    @cache = ActiveSupport::Cache::MemoryStore.new
    @auto_sync = Rails.configuration.x.soundcloud_auto_sync
    Rails.configuration.x.soundcloud_auto_sync = true
  end

  teardown { Rails.configuration.x.soundcloud_auto_sync = @auto_sync }

  test "enqueues a sync at most once per interval" do
    Rails.stub(:cache, @cache) do
      3.times { SoundcloudSyncJob.enqueue_if_due }
      assert_equal 1, enqueued_jobs.size

      travel(SoundcloudSyncJob::INTERVAL + 1.minute) { SoundcloudSyncJob.enqueue_if_due }
      assert_equal 2, enqueued_jobs.size
    end
  end

  test "does nothing when auto sync is off" do
    Rails.configuration.x.soundcloud_auto_sync = false

    Rails.stub(:cache, @cache) do
      assert_no_enqueued_jobs { SoundcloudSyncJob.enqueue_if_due }
    end
  end

  test "imports GrooveCore and both founders" do
    results = [["GrooveCore", { created: 1, updated: 0, removed: 0 }], ["Just Seba", "down"]]

    SoundcloudImporter.stub(:sync_all, results) do
      assert_nothing_raised { SoundcloudSyncJob.perform_now }
    end
  end

  test "syncs one importer per profile" do
    profiles = []
    fake = Struct.new(:profiles) { def call = { created: 0, updated: 0, removed: 0 } }
    SoundcloudImporter.stub(:new, ->(**options) { profiles << options; fake.new }) { SoundcloudSyncJob.perform_now }

    assert_equal [nil, "just-seba", "tomas"], profiles.map { |options| options[:owner_slug] }
  end
end
