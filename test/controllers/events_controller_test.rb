require "test_helper"

class EventsControllerTest < ActionDispatch::IntegrationTest
  test "lists every listed event with its location" do
    Event.update_all(listed: false)
    Event.create!(title: "GrooveCore @ The Belfry Bar", location: "Fitzroy, VIC", listed: true)
    Event.create!(title: "GrooveCore In The Bush", location: "Melbourne, VIC", listed: true)
    Event.create!(title: "Not Public")

    get events_path

    assert_response :success
    assert_select "h1.page-title", "Events"
    assert_select ".event-list__item", count: 2
    assert_select ".event-list__title", "GrooveCore @ The Belfry Bar"
    assert_select ".event-list__meta", /Fitzroy, VIC/
    assert_select ".event-list__title", text: "Not Public", count: 0
  end

  test "does not label events as past or upcoming" do
    Event.create!(title: "Some Night", location: "Fitzroy, VIC", listed: true)

    get events_path

    assert_select ".event-list", text: /past|upcoming/i, count: 0
  end

  test "shows a message when there are no listed events" do
    Event.update_all(listed: false)

    get events_path

    assert_select ".event-list__empty"
  end

  test "sets SEO tags" do
    get events_path

    assert_select "title", "Events in Melbourne, Albury & Sydney | GrooveCore"
    assert_select "meta[name=description]"
    assert_select "link[rel=canonical][href=?]", "http://www.example.com/events"
    assert_select "h1", count: 1
  end

  test "event titles link to their event page" do
    event = events(:one)

    get events_path

    assert_select "a.event-list__title[href=?]", event_path(event), text: event.title
  end

  test "shows a listed event with its hero image" do
    event = events(:one)
    event.hero_image.attach(io: file_fixture("hero.jpg").open, filename: "hero.jpg")

    get event_path(event)

    assert_response :success
    assert_select "h1.page-title", event.title
    assert_select ".event-page__meta", event.location
    assert_select "img.event-hero__image[fetchpriority=high][width='1920'][height='1080']" do |images|
      srcset = images.first["srcset"]
      Event::HERO_WIDTHS.each { |width| assert_includes srcset, " #{width}w" }
      assert_match %r{/rails/active_storage/representations/proxy/}, srcset
    end
    # Desktop swaps to square crops for the right-half layout.
    assert_select "picture source[media='(min-width: 992px)'][sizes=?]", "50vw" do |sources|
      Event::SIDE_WIDTHS.each { |width| assert_includes sources.first["srcset"], " #{width}w" }
    end
    assert_select "meta[property='og:image'][content*='/representations/proxy/']"
    assert_select "meta[name='twitter:card'][content=summary_large_image]"
  end

  test "event pages have no rotating logo and span the full width" do
    get event_path(events(:one))

    assert_select ".site-logo", count: 0
    assert_select "main.main--full-bleed"
    assert_select "main.container", count: 0
    assert_select ".event-page .event-page__content h1.page-title"
  end

  test "other pages keep the rotating logo" do
    get events_path

    assert_select ".site-logo.rotating"
    assert_select "main.container"
  end

  test "image comes first in the markup so it sits on top on phones" do
    event = events(:one)
    event.hero_image.attach(io: file_fixture("hero.jpg").open, filename: "hero.jpg")

    get event_path(event)

    assert_select ".event-page > .event-hero + .event-page__content"
  end

  test "shows an event without a hero image" do
    get event_path(events(:one))

    assert_response :success
    assert_select ".event-hero", count: 0
    assert_select ".event-page--no-image"
    assert_select "meta[name='twitter:card'][content=summary]"
  end

  test "sets SEO tags on the event page" do
    event = events(:one)

    get event_path(event)

    assert_select "title", "#{event.title} – #{event.location} | GrooveCore"
    assert_select "meta[name=description][content*=?]", event.title
    assert_select "link[rel=canonical][href=?]", event_url(event)
    assert_select "h1", count: 1
    assert_select "script[type='application/ld+json']", text: /"@type":"BreadcrumbList"/
  end

  test "redirects bare or outdated event URLs to the current one" do
    event = events(:one)

    get event_path(id: event.id)
    assert_redirected_to event_path(event)
    assert_response :moved_permanently

    get event_path(id: "#{event.id}-old-name")
    assert_redirected_to event_path(event)
  end

  test "unlisted events are not public" do
    assert_raises(ActiveRecord::RecordNotFound) { get event_path(events(:two)) }
  end

  test "renders the new event form" do
    get new_event_path

    assert_response :success
  end

  test "creates an unlisted event" do
    assert_difference "Event.count", 1 do
      post events_path, params: { event: { title: "Warehouse Night", event_date: "2027-01-15", ticket_price: "30" } }
    end

    assert_redirected_to events_path
    assert_not Event.last.listed?
  end
end
