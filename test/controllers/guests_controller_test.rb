require "test_helper"

class GuestsControllerTest < ActionDispatch::IntegrationTest
  test "lists every guest with their nights" do
    get guests_path

    assert_response :success
    assert_select "h1", "Guests"
    assert_select ".surface .guest-list .guest-list__item", count: Guest.all.size
    assert_select ".guest-list__item:first-child h2.guest-list__name", Guest.all.first.name
    assert_select "#chic-daddy .guest-list__night", count: 2
    assert_select "#chic-daddy .guest-list__dates time", count: 6
    assert_select "#chic-daddy .guest-list__night:first-child time:first-child[datetime='2026-08-21']", "21 Aug 2026"
    assert_select "#chic-daddy .guest-list__night:last-child time:first-child[datetime='2025-08-03']", "3 Aug 2025"
    assert_select "#bbq-baz time[datetime='2026-09']", "Sep 2026"
    assert_select "#kevin-di-serna .guest-list__note", /Tomorrowland/
    assert_select "#kevin-di-serna .guest-list__origin", "Argentina"
  end

  test "links guests to their Instagram, in a new tab with an accessible name" do
    get guests_path

    with_instagram = Guest.all.select(&:instagram_url)
    assert_select "a.guest-list__instagram", count: with_instagram.size
    assert_select "#kevin-di-serna a.guest-list__instagram[href='https://www.instagram.com/kevindiserna/'][target=_blank][rel=noopener][aria-label=?]",
                  "Kevin Di Serna on Instagram (opens in a new tab)", text: /@kevindiserna/
    assert_select "#donfe a.guest-list__instagram", count: 0
  end

  test "links a night to its event page when the event is listed" do
    event = Event.create!(title: "GrooveCore Sundays @ The Lucky Cat", listed: true)

    get guests_path

    assert_equal "groovecore-sundays-the-lucky-cat", event.slug
    assert_select "#donfe a.guest-list__place--link[href=?]", event_path(event), text: "GrooveCore Sundays @ Lucky Cat, Darlinghurst"
    assert_select "#donfe span.guest-list__place", "GrooveCore @ Lucky Cat, Darlinghurst"
  end

  test "shows nights as plain text when there is no event page" do
    Event.where(slug: Guest.event_slugs).destroy_all

    get guests_path

    assert_select "a.guest-list__place--link", count: 0
    assert_select "#donfe span.guest-list__place", text: "GrooveCore Sundays @ Lucky Cat, Darlinghurst"
  end

  test "sets SEO tags and structured data" do
    get guests_path

    assert_select "title", "Guest DJs at Our Nights in Sydney & Albury | GrooveCore"
    assert_select "meta[name=description][content*='guest DJs who have played for GrooveCore']"
    assert_select "link[rel=canonical][href=?]", "http://www.example.com/guests"
    assert_select "h1", count: 1

    data = JSON.parse(css_select("script[type='application/ld+json']").first.text)
    assert_equal "ItemList", data["@type"]
    assert_equal Guest.all.size, data["itemListElement"].size
    kevin = data["itemListElement"].map { |entry| entry["item"] }.find { |item| item["name"] == "Kevin Di Serna" }
    assert_equal "Person", kevin["@type"]
    assert_equal ["https://www.instagram.com/kevindiserna/"], kevin["sameAs"]
    assert_equal "http://www.example.com/guests#kevin-di-serna", kevin["url"]
  end
end
