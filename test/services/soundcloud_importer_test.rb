require "test_helper"
require "minitest/mock"

class SoundcloudImporterTest < ActiveSupport::TestCase
  PROFILE = "https://soundcloud.com/groove_core".freeze

  setup { Session.delete_all }

  def track(id, overrides = {})
    {
      "id" => id, "kind" => "track", "sharing" => "public", "streamable" => true, "state" => "finished",
      "title" => "Track #{id}", "description" => "", "genre" => "House", "duration" => 5_302_129,
      "permalink_url" => "https://soundcloud.com/groove_core/track-#{id}",
      "created_at" => "2023-09-17T03:49:14Z", "display_date" => "2023-09-17T03:49:14Z",
      "user" => { "username" => "GROOVE CORE" }
    }.merge(overrides)
  end

  def profile_html
    hydration = [
      { "hydratable" => "apiClient", "data" => { "id" => "client123" } },
      { "hydratable" => "user", "data" => { "id" => 42 } }
    ]
    "<html><script>window.__sc_hydration = #{hydration.to_json};</script></html>"
  end

  def repost(id, overrides = {})
    { "type" => "track-repost", "track" => track(id, overrides.reverse_merge("user" => { "username" => "Tomas" })) }
  end

  # A fetcher that serves the profile page, the given pages of own tracks, and
  # the stream (own uploads and reposts) given as `stream:`.
  def fetcher(*pages, stream: [])
    requested = []
    callable = lambda do |url|
      requested << url
      next profile_html if url == PROFILE
      next({ "collection" => stream, "next_href" => nil }.to_json) if url.include?("/stream/users/")

      index = url.include?("page=2") ? 1 : 0
      pages.fetch(index).to_json
    end
    [callable, requested]
  end

  test "imports public tracks as sessions" do
    callable, requested = fetcher({ "collection" => [track(1)], "next_href" => nil })

    result = SoundcloudImporter.new(fetcher: callable).call

    assert_equal({ created: 1, updated: 0, removed: 0 }, result)
    session = Session.find_by!(soundcloud_id: 1)
    assert_equal "Track 1", session.title
    assert_equal "House", session.genre
    assert_equal "1:28:22", session.duration
    assert_equal "GROOVE CORE", session.artist
    assert_equal "https://soundcloud.com/groove_core/track-1", session.soundcloud_url
    assert_equal Time.utc(2023, 9, 17, 3, 49, 14), session.published_at
    assert requested.drop(1).all? { |url| url.include?("client_id=client123") }
    assert requested.any? { |url| url.include?("/users/42/tracks") }
  end

  test "is repeatable: a second run updates instead of duplicating" do
    callable, = fetcher({ "collection" => [track(1)] })
    SoundcloudImporter.new(fetcher: callable).call

    callable, = fetcher({ "collection" => [track(1, "title" => "Renamed")] })
    result = SoundcloudImporter.new(fetcher: callable).call

    assert_equal({ created: 0, updated: 1, removed: 0 }, result)
    assert_equal ["Renamed"], Session.pluck(:title)
  end

  test "imports reposted tracks, flagged and credited to the original artist" do
    callable, requested = fetcher(
      { "collection" => [track(1)] },
      stream: [{ "type" => "track", "track" => track(1) }, repost(2), { "type" => "playlist-repost", "playlist" => {} }]
    )

    result = SoundcloudImporter.new(fetcher: callable).call

    assert_equal 2, result[:created]
    assert_not Session.find_by!(soundcloud_id: 1).reposted?
    reposted = Session.find_by!(soundcloud_id: 2)
    assert reposted.reposted?
    assert_equal "Tomas", reposted.artist
    assert requested.any? { |url| url.include?("/stream/users/42") }
  end

  test "skips reposts that are private, unfinished or not embeddable" do
    callable, = fetcher(
      { "collection" => [] },
      stream: [repost(2, "sharing" => "private"), repost(3, "state" => "processing"),
               repost(4, "embeddable_by" => "nobody"), { "type" => "track-repost", "track" => nil }, repost(5)]
    )

    SoundcloudImporter.new(fetcher: callable).call

    assert_equal [5], Session.pluck(:soundcloud_id)
  end

  test "a track that stops being reposted is removed" do
    Session.create!(title: "Old repost", soundcloud_id: 99, reposted: true, soundcloud_url: "https://soundcloud.com/tomasrdc/old")
    callable, = fetcher({ "collection" => [track(1)] })

    result = SoundcloudImporter.new(fetcher: callable).call

    assert_equal 1, result[:removed]
    assert_not Session.exists?(soundcloud_id: 99)
  end

  test "skips private and unfinished tracks" do
    callable, = fetcher({ "collection" => [track(1), track(2, "sharing" => "private"), track(3, "state" => "processing")] })

    SoundcloudImporter.new(fetcher: callable).call

    assert_equal [1], Session.pluck(:soundcloud_id)
  end

  test "follows pagination" do
    callable, = fetcher(
      { "collection" => [track(1)], "next_href" => "https://api-v2.soundcloud.com/users/42/tracks?page=2" },
      { "collection" => [track(2)], "next_href" => nil }
    )

    result = SoundcloudImporter.new(fetcher: callable).call

    assert_equal 2, result[:created]
  end

  test "removes sessions no longer on SoundCloud, but keeps manual ones" do
    gone = Session.create!(title: "Gone", soundcloud_id: 99, soundcloud_url: "https://soundcloud.com/groove_core/gone")
    manual = Session.create!(title: "Manual")
    callable, = fetcher({ "collection" => [track(1)] })

    result = SoundcloudImporter.new(fetcher: callable).call

    assert_equal 1, result[:removed]
    assert_not Session.exists?(gone.id)
    assert Session.exists?(manual.id)
  end

  test "an empty answer never wipes existing sessions" do
    Session.create!(title: "Keep", soundcloud_id: 99, soundcloud_url: "https://soundcloud.com/groove_core/keep")
    callable, = fetcher({ "collection" => [] })

    result = SoundcloudImporter.new(fetcher: callable).call

    assert_equal 0, result[:removed]
    assert_equal 1, Session.count
  end

  test "raises a clear error when the profile page has no data" do
    error = assert_raises(SoundcloudImporter::Error) do
      SoundcloudImporter.new(fetcher: ->(_url) { "<html></html>" }).call
    end

    assert_match(/profile data/, error.message)
  end

  test "a founder's profile is imported for their page only, without reposts" do
    callable, requested = fetcher({ "collection" => [track(1)] }, stream: [repost(2)])

    result = SoundcloudImporter.new(profile_url: PROFILE, owner_slug: "tomas", fetcher: callable).call

    assert_equal({ created: 1, updated: 0, removed: 0 }, result)
    session = Session.find_by!(soundcloud_id: 1)
    assert_equal "tomas", session.owner_slug
    assert_not session.reposted?
    assert_not Session.exists?(soundcloud_id: 2)
    assert requested.none? { |url| url.include?("/stream/users/") }
    assert_empty Session.playable
  end

  test "a founder's import only prunes that founder's tracks" do
    Session.create!(title: "Gone", soundcloud_id: 90, owner_slug: "tomas", soundcloud_url: "https://soundcloud.com/tomasrdc/gone")
    Session.create!(title: "Other founder", soundcloud_id: 91, owner_slug: "just-seba", soundcloud_url: "https://soundcloud.com/justseba/x")
    Session.create!(title: "GrooveCore", soundcloud_id: 92, soundcloud_url: "https://soundcloud.com/groove_core/x")
    callable, = fetcher({ "collection" => [track(1)] })

    result = SoundcloudImporter.new(profile_url: PROFILE, owner_slug: "tomas", fetcher: callable).call

    assert_equal 1, result[:removed]
    assert_equal [91, 92], Session.where(soundcloud_id: [90, 91, 92]).pluck(:soundcloud_id).sort
  end

  test "a founder's import leaves a track GrooveCore already lists alone" do
    existing = Session.create!(title: "Shared", soundcloud_id: 1, reposted: true, soundcloud_url: "https://soundcloud.com/tomasrdc/track-1")
    callable, = fetcher({ "collection" => [track(1)] })

    result = SoundcloudImporter.new(profile_url: PROFILE, owner_slug: "tomas", fetcher: callable).call

    assert_equal 0, result[:created] + result[:updated]
    assert_nil existing.reload.owner_slug
    assert existing.reposted?
  end

  test "the GrooveCore import takes back a track a founder had" do
    Session.create!(title: "Mine", soundcloud_id: 1, owner_slug: "tomas", soundcloud_url: "https://soundcloud.com/tomasrdc/track-1")
    callable, = fetcher({ "collection" => [] }, stream: [repost(1)])

    SoundcloudImporter.new(fetcher: callable).call

    assert_nil Session.find_by!(soundcloud_id: 1).owner_slug
    assert Session.find_by!(soundcloud_id: 1).reposted?
  end

  test "skips tracks that cannot be embedded" do
    callable, = fetcher({ "collection" => [track(1, "embeddable_by" => "nobody"), track(2)] })

    SoundcloudImporter.new(fetcher: callable).call

    assert_equal [2], Session.pluck(:soundcloud_id)
  end

  test "sync_all imports GrooveCore and each founder, and reports a failing profile" do
    calls = []
    importer = Class.new do
      def initialize(calls, **options) = (@calls, @options = calls, options)
      def call
        @calls << @options[:owner_slug]
        raise SoundcloudImporter::Error, "down" if @options[:owner_slug] == "just-seba"

        { created: 0, updated: 0, removed: 0 }
      end
    end

    results = SoundcloudImporter.stub(:new, ->(**options) { importer.new(calls, **options) }) { SoundcloudImporter.sync_all }

    assert_equal [nil, "just-seba", "tomas"], calls
    assert_equal ["GrooveCore", "Just Seba", "Tomas"], results.map(&:first)
    assert_equal "down", results[1].last
    assert_kind_of Hash, results[2].last
  end
end
