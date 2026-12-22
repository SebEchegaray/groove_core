require "test_helper"

class HomeControllerTest < ActionDispatch::IntegrationTest
  setup do
    PastEvent.delete_all
    Event.delete_all
  end

  test "renders a section for each content type" do
    get root_path

    assert_response :success
    assert_select ".homepage-section__title", count: 3
  end

  test "lists the five newest listed events and links to all of them" do
    7.times { |i| Event.create!(title: "Event #{i + 1}", location: "Fitzroy, VIC", listed: true) }
    Event.create!(title: "Unlisted Event")

    get root_path

    assert_select ".event-list__item", count: Event::HOMEPAGE_LIMIT
    assert_select ".event-list__item:first-child .event-list__title", text: "Event 7"
    assert_select ".event-list__title", text: "Event 3"
    assert_select ".event-list__title", text: "Event 2", count: 0
    assert_select ".event-list__title", text: "Unlisted Event", count: 0
    assert_select "a.event-list__more[href=?]", events_path, text: /See more Events/
  end

  test "section toggles are accessible buttons" do
    get root_path

    assert_select "button.homepage-section__toggle[aria-expanded=false][aria-controls=events-content]"
    assert_select "#events-content"
  end

  test "loads Lenis smooth scrolling" do
    get root_path

    assert_select "body[data-controller~=smooth-scroll]"
    assert_select "script[type=importmap]", text: /"lenis":/
  end

  test "sets SEO tags" do
    get root_path

    assert_select "html[lang=en-AU]"
    assert_select "title", ApplicationHelper::DEFAULT_TITLE
    assert_select "meta[name=description][content=?]", ApplicationHelper::DEFAULT_DESCRIPTION
    assert_select "link[rel=canonical][href=?]", "http://www.example.com/"
    assert_select "meta[property='og:title']"
    assert_select "h1.visually-hidden", count: 1
    assert_select "script[type='application/ld+json']", text: /"@type":"Organization"/
  end
end
