require "test_helper"
require "minitest/mock"

class SoundcloudAutoSyncTest < ActionDispatch::IntegrationTest
  include ActiveJob::TestHelper

  setup do
    @auto_sync = Rails.configuration.x.soundcloud_auto_sync
    Rails.configuration.x.soundcloud_auto_sync = true
  end

  teardown { Rails.configuration.x.soundcloud_auto_sync = @auto_sync }

  test "browsing the homepage and the Sessions page checks SoundCloud once per interval" do
    Rails.stub(:cache, ActiveSupport::Cache::MemoryStore.new) do
      assert_enqueued_jobs(1, only: SoundcloudSyncJob) do
        get root_path
        get sessions_path
        get root_path
      end
    end
  end

  test "other pages do not check SoundCloud" do
    Rails.stub(:cache, ActiveSupport::Cache::MemoryStore.new) do
      assert_no_enqueued_jobs(only: SoundcloudSyncJob) { get events_path }
    end
  end
end
