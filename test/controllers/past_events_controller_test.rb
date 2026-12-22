require "test_helper"

class PastEventsControllerTest < ActionDispatch::IntegrationTest
  test "lists past events" do
    get past_events_path

    assert_response :success
  end
end
