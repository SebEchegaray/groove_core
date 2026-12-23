require "test_helper"

class HomeControllerTest < ActionDispatch::IntegrationTest
  setup do
    PastEvent.delete_all
    Event.delete_all
  end

  test "renders a numbered, always open block for each part of the site" do
    get root_path

    assert_response :success
    assert_select "section.home-block", count: 4
    assert_select "section.home-block h2.home-block__title", count: 4
    %w[events sessions guests about].each_with_index do |id, index|
      assert_select "section.home-block##{id}[aria-labelledby=#{id}-title]" do
        assert_select ".home-block__number", format("%02d", index + 1)
        assert_select "h2##{id}-title"
      end
    end
    assert_select "button[aria-expanded]", count: 0
  end

  test "opens with a statement and a short lead, with no tagline or residency" do
    get root_path

    assert_select "section.home-intro h1.home-intro__title", text: /\AStrictly underground\.\s*\z/
    assert_select ".home-intro__lead", /GrooveCore is underground music for people who come to listen/
    assert_select ".home-intro__subtitle", count: 0
    assert_select ".home-intro__residency", count: 0
    assert_no_match(/Electronic music from Melbourne, Sydney/, response.body)
    assert_no_match(/residency/i, response.body)
    assert_select ".home-marquee[aria-hidden=true]"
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
    assert_select "#events a.more-link[href=?]", events_path, text: /All events/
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
    assert_select "#sessions a.more-link[href=?]", sessions_path, text: /All sessions/
  end

  test "shows the most recent guests as a line-up and links to all of them" do
    get root_path

    assert_select "#guests .home-block__summary", "#{Guest.all.size} selectors have stepped behind the decks with us."
    assert_select "#guests ul.lineup li.lineup__item", count: Guest::HOMEPAGE_LIMIT
    first = Guest.all.first
    assert_select "#guests .lineup__item:first-child a.lineup__name[href=?]", guests_path(anchor: first.slug), text: first.name
    assert_select "#guests a.more-link[href=?]", guests_path, text: /All guests/
  end

  test "the About block links to both founders and the story" do
    get root_path

    Founder.all.each do |founder|
      assert_select "#about a.home-about__link[href=?]", founder_path(founder), text: founder.name
    end
    assert_select "#about a.more-link[href=?]", about_path, text: /Our story/
  end

  test "sets SEO tags" do
    get root_path

    assert_select "html[lang=en-AU]"
    assert_select "title", ApplicationHelper::DEFAULT_TITLE
    assert_select "meta[name=description][content=?]", ApplicationHelper::DEFAULT_DESCRIPTION
    assert_select "link[rel=canonical][href=?]", "http://www.example.com/"
    assert_select "meta[property='og:title']"
    assert_select "h1", count: 1
    assert_select "h1.visually-hidden", count: 0
    assert_select "script[type='application/ld+json']", text: /"@type":"Organization"/
  end
end
