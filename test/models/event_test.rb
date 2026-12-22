require "test_helper"

class EventTest < ActiveSupport::TestCase
  test "events are unlisted by default" do
    assert_not Event.new.listed?
  end

  test "listed returns only listed events in creation order" do
    Event.update_all(listed: false)
    second = Event.create!(title: "Second", listed: true)
    Event.create!(title: "Hidden")
    third = Event.create!(title: "Third", listed: true)

    assert_equal [second, third], Event.listed.to_a
  end
end
