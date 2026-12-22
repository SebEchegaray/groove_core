require "test_helper"

class EventTest < ActiveSupport::TestCase
  test "events are unlisted by default" do
    assert_not Event.new.listed?
  end

  test "listed returns only listed events, most recently added first" do
    Event.update_all(listed: false)
    second = Event.create!(title: "Second", listed: true)
    Event.create!(title: "Hidden")
    third = Event.create!(title: "Third", listed: true)

    assert_equal [third, second], Event.listed.to_a
  end
end
