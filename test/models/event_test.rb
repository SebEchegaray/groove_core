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

  test "new events go to the top, and position can move an event down the list" do
    Event.update_all(listed: false)
    first = Event.create!(title: "First", listed: true)
    second = Event.create!(title: "Second", listed: true)
    slotted_in = Event.create!(title: "Slotted In", listed: true, position: first.position)

    assert_operator second.position, :>, first.position
    assert_equal [second, slotted_in, first], Event.listed.to_a
  end

  test "URLs use a slug made from the title, without the ID" do
    event = Event.create!(title: "GrooveCore @ Angel Bar")

    assert_equal "groovecore-angel-bar", event.slug
    assert_equal "groovecore-angel-bar", event.to_param
  end

  test "duplicate titles get a numbered slug" do
    first = Event.create!(title: "Warehouse Night")
    second = Event.create!(title: "Warehouse Night")

    assert_equal "warehouse-night", first.slug
    assert_equal "warehouse-night-2", second.slug
  end

  test "the slug stays the same when the title changes" do
    event = Event.create!(title: "Old Name")
    event.update!(title: "New Name")

    assert_equal "old-name", event.reload.slug
  end

  test "finds events from old ID-based URLs" do
    event = Event.create!(title: "Some Night")

    assert_equal event, Event.find_by_legacy_param(event.id.to_s)
    assert_equal event, Event.find_by_legacy_param("#{event.id}-some-night")
    assert_nil Event.find_by_legacy_param("some-night")
  end

  test "hero image has 16:9 WebP variants and a social image" do
    variants = Event.reflect_on_attachment(:hero_image).variants

    assert_equal Event.hero_variant_names.sort, variants.keys.sort
    assert_equal [1920, 1080], variants[:hero_1920][:resize_to_fill].first(2)
    assert_equal :webp, variants[:hero_1920][:format]
    assert_equal [1440, 1440], variants[:side_1440][:resize_to_fill].first(2)
    assert_equal :jpeg, variants[:social][:format]
  end
end
