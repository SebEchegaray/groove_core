require "test_helper"

class FounderTest < ActiveSupport::TestCase
  test "there are two founders with their slugs and origins" do
    assert_equal %w[just-seba tomas], Founder.all.map(&:slug)
    assert_equal "San Juan, Argentina", Founder.find_by_slug!("just-seba").origin
    assert_equal "Córdoba, Argentina", Founder.find_by_slug!("tomas").origin
  end

  test "to_param is the slug" do
    assert_equal "tomas", Founder.find_by_slug!("tomas").to_param
  end

  test "an unknown slug raises RecordNotFound" do
    assert_raises(ActiveRecord::RecordNotFound) { Founder.find_by_slug!("nobody") }
  end

  test "sessions are matched on the artist name, ignoring case" do
    Session.delete_all
    mine = Session.create!(title: "A", artist: "JUST SEBA", soundcloud_url: "https://soundcloud.com/justseba/a")
    Session.create!(title: "B", artist: "Tomas", soundcloud_url: "https://soundcloud.com/tomasrdc/b")
    Session.create!(title: "No link", artist: "Just Seba")

    assert_equal [mine], Founder.find_by_slug!("just-seba").sessions.to_a
  end

  test "every founder has a portrait in the asset pipeline" do
    Founder.all.each do |founder|
      [founder.photo, founder.photo_webp(320), founder.photo_webp(500)].each do |path|
        assert Rails.root.join("app/assets/images", path).exist?, "missing #{path}"
      end
    end
  end

  test "profile_urls lists SoundCloud and Instagram" do
    assert_equal ["https://soundcloud.com/tomasrdc", "https://www.instagram.com/tomasrdc/"], Founder.find_by_slug!("tomas").profile_urls
    assert_equal ["https://soundcloud.com/justseba", "https://www.instagram.com/justseba_groovecore/"], Founder.find_by_slug!("just-seba").profile_urls
  end

  test "Instagram is optional" do
    founder = Founder.new(slug: "x", name: "X", origin: "Y", soundcloud_url: "https://soundcloud.com/x")

    assert_equal ["https://soundcloud.com/x"], founder.profile_urls
  end
end
