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
    assert_select "a.more-link[href=?]", events_path, text: /See more Events/
  end

  test "lists the three newest sessions and links to all of them" do
    Session.delete_all
    4.times do |i|
      Session.create!(title: "Session #{i + 1}", soundcloud_url: "https://soundcloud.com/groove_core/s#{i + 1}",
                      published_at: (4 - i).days.ago)
    end
    Session.create!(title: "No link")

    get root_path

    assert_select ".session-list__item", count: Session::HOMEPAGE_LIMIT
    assert_select ".session-list__item:first-child .session-list__title", text: "Session 4"
    assert_select ".session-list__title", text: "Session 1", count: 0
    assert_select ".session-list__title", text: "No link", count: 0
    assert_select ".session-scroll[tabindex='0'][role=region]"
    assert_select "a.more-link[href=?]", sessions_path, text: /See more Sessions/
  end

  test "shows the six most recent guests and links to all of them" do
    get root_path

    assert_select ".homepage-section__title", text: "Guests"
    assert_select ".homepage-section__title", text: "Showcases", count: 0
    assert_select "#guests-content .guest-list__item", count: Guest::HOMEPAGE_LIMIT
    assert_select "#guests-content .guest-list__item:first-child h3.guest-list__name", Guest.all.first.name
    assert_select "#guests-content .guest-list__meta", count: Guest::HOMEPAGE_LIMIT
    assert_select "#guests-content .guest-list__nights", count: 0
    assert_select "#guests-content a.more-link[href=?]", guests_path, text: /See all Guests/
  end

  test "section toggles are accessible buttons" do
    get root_path

    assert_select "button.homepage-section__toggle[aria-expanded=false][aria-controls=events-content]"
    assert_select "#events-content"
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
