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
