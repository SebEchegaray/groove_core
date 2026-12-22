require "test_helper"

class EventsControllerTest < ActionDispatch::IntegrationTest
  test "renders the new event form" do
    get new_event_path

    assert_response :success
  end

  test "creates an event" do
    assert_difference "Event.count", 1 do
      post events_path, params: { event: { title: "Warehouse Night", event_date: "2027-01-15", ticket_price: "30" } }
    end

    assert_redirected_to root_path
    assert_equal "Warehouse Night", Event.last.title
  end
end
