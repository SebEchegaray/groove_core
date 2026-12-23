require "test_helper"

class PagesControllerTest < ActionDispatch::IntegrationTest
  test "about page tells the GrooveCore story" do
    get about_path

    assert_response :success
    assert_select "h1", count: 1
    assert_select "h1.page-title", "About Us"
    assert_select ".about__story h2", count: 4
    assert_select ".about__story", text: /Melbourne/
    assert_select ".about__story", text: /San Juan/
    assert_select ".about__story", text: /Córdoba/
    assert_select ".about__story", text: /strictly underground/i
    assert_select ".about__story", text: /long set/i
    assert_select ".about__story", text: /Sydney/
    assert_select ".about__story", text: /Albury, VIC/
  end

  test "is told in the third person" do
    get about_path

    assert_select ".about__lead, .about__story", text: /\b(we|our|us)\b/i, count: 0
  end

  test "shows the founders photo with alt text, size and WebP sources" do
    get about_path

    assert_select "figure.about__figure picture source[type='image/webp'][srcset*='640w'][srcset*='1024w'][sizes]"
    assert_select "img.about__photo[alt*=founders][width='1024'][height='679'][fetchpriority=high]", count: 1
    assert_select "figcaption", /Just Seba and Tomas/
  end

  test "names in the story link to the founders' SoundCloud profiles" do
    get about_path

    assert_select "a.about__link[href='https://soundcloud.com/justseba'][target=_blank][rel=noopener][aria-label*='Just Seba']", text: "Just Seba"
    assert_select "a.about__link[href='https://soundcloud.com/tomasrdc'][aria-label*=Tomas]", text: "Tomas"
  end

  test "links on to events and sessions" do
    get about_path

    assert_select ".about__story a[href=?]", events_path
    assert_select ".about__story a[href=?]", sessions_path
  end

  test "sets SEO tags and structured data" do
    get about_path

    assert_select "title", "About GrooveCore: Underground Electronic Music from Melbourne"
    assert_select "meta[name=description][content*='Melbourne']"
    assert_select "link[rel=canonical][href=?]", "http://www.example.com/about"
    assert_select "meta[property='og:url'][content=?]", "http://www.example.com/about"
    assert_select "meta[property='og:image'][content*='founders']"
    assert_select "meta[name='twitter:card'][content=summary_large_image]"
    assert_select "script[type='application/ld+json']", text: /"@type":"AboutPage"/
    assert_select "script[type='application/ld+json']", text: /"founder":\[/
  end

  test "the About Us nav link is highlighted" do
    get about_path

    assert_select "nav a[href=?][aria-current=page]", about_path, text: "About Us"
    assert_select "nav a[aria-current]", count: 1
  end
end
