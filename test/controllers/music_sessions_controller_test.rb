require "test_helper"

class MusicSessionsControllerTest < ActionDispatch::IntegrationTest
  test "lists every session, newest first, each with a lazy SoundCloud player" do
    get sessions_path

    assert_response :success
    assert_select "h1.page-title", "Sessions"
    assert_select ".session-list__item", count: 2
    assert_select ".session-list__item:first-child .session-list__title", text: "Second Session"
    assert_select "iframe[data-src^='https://w.soundcloud.com/player/'][title]", count: 2
    assert_select "iframe[src]", count: 0
  end

  test "reposted sessions say who they are from" do
    Session.create!(title: "Reposted Set", artist: "Tomas", reposted: true, published_at: 1.day.from_now,
                    soundcloud_url: "https://soundcloud.com/tomasrdc/reposted-set")

    get sessions_path

    assert_select ".session-list__item:first-child .session-list__meta", text: /Reposted from Tomas/
    assert_select ".session-list__item:last-child .session-list__meta", text: /Reposted/, count: 0
    assert_select "script[type='application/ld+json']", text: /"name":"Tomas"/
  end

  test "sets SEO tags" do
    get sessions_path

    assert_select "title", /Sessions/
    assert_select "meta[name=description]"
    assert_select "link[rel=canonical][href=?]", "http://www.example.com/sessions"
    assert_select "script[type='application/ld+json']", text: /"@type":"ItemList"/
  end

  test "the Sessions nav link is highlighted on the page" do
    get sessions_path

    assert_select "nav a[href=?][aria-current=page]", sessions_path, text: "Sessions"
    assert_select "nav a[aria-current]", count: 1
  end

  test "the nav links to Sessions from other pages" do
    get root_path

    assert_select "nav a[href=?]", sessions_path, text: "Sessions"
    assert_select "nav a[href=?][aria-current]", sessions_path, count: 0
  end

  test "login is still available" do
    get login_path

    assert_response :success
  end
end
