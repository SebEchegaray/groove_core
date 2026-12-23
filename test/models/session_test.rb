require "test_helper"

class SessionTest < ActiveSupport::TestCase
  setup { Session.delete_all }

  test "playable returns sessions with a SoundCloud link, newest first" do
    old = Session.create!(title: "Old", soundcloud_url: "https://soundcloud.com/groove_core/old", published_at: 2.years.ago)
    new = Session.create!(title: "New", soundcloud_url: "https://soundcloud.com/groove_core/new", published_at: 1.day.ago)
    Session.create!(title: "No link")

    assert_equal [new, old], Session.playable.to_a
  end

  test "accepts only https soundcloud.com links" do
    assert Session.new(title: "ok", soundcloud_url: "https://soundcloud.com/groove_core/x").valid?
    assert_not Session.new(title: "http", soundcloud_url: "http://soundcloud.com/groove_core/x").valid?
    assert_not Session.new(title: "other", soundcloud_url: "https://evil.example/soundcloud.com").valid?
    assert_not Session.new(title: "script", soundcloud_url: "javascript:alert(1)").valid?
  end

  test "soundcloud link and id are unique" do
    Session.create!(title: "A", soundcloud_id: 1, soundcloud_url: "https://soundcloud.com/groove_core/a")

    assert_not Session.new(title: "B", soundcloud_id: 1).valid?
    assert_not Session.new(title: "C", soundcloud_url: "https://soundcloud.com/groove_core/a").valid?
  end

  test "format_duration" do
    assert_equal "1:28:22", Session.format_duration(5_302_129)
    assert_equal "4:05", Session.format_duration(245_000)
  end

  test "playable leaves out tracks from a founder's own profile" do
    mine = Session.create!(title: "GrooveCore", soundcloud_url: "https://soundcloud.com/groove_core/a")
    Session.create!(title: "Tomas own", owner_slug: "tomas", soundcloud_url: "https://soundcloud.com/tomasrdc/a")

    assert_equal [mine], Session.playable.to_a
  end

  test "for_founder returns their own profile and GrooveCore sessions credited to them, newest first" do
    tomas = Founder.find_by_slug!("tomas")
    own = Session.create!(title: "Own", owner_slug: "tomas", soundcloud_url: "https://soundcloud.com/tomasrdc/own", published_at: 3.days.ago)
    credited = Session.create!(title: "Credited", artist: "Tomas", reposted: true, soundcloud_url: "https://soundcloud.com/tomasrdc/c", published_at: 1.day.ago)
    Session.create!(title: "Other founder", owner_slug: "just-seba", soundcloud_url: "https://soundcloud.com/justseba/x")
    Session.create!(title: "GrooveCore", artist: "GROOVE CORE", soundcloud_url: "https://soundcloud.com/groove_core/y")
    Session.create!(title: "No link", owner_slug: "tomas")

    assert_equal [credited, own], Session.for_founder(tomas).to_a
  end
end
