require "test_helper"
require "minitest/mock"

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

  test "names in the story open the founders' own pages" do
    get about_path

    assert_select "a.about__link[href=?]", "/about/just-seba", text: "Just Seba"
    assert_select "a.about__link[href=?]", "/about/tomas", text: "Tomas"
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

  test "each founder has a page with an h1, where they are from and a link to SoundCloud" do
    Founder.all.each do |founder|
      get founder_path(founder)

      assert_response :success
      assert_select "h1.page-title", founder.name
      assert_select ".founder__meta", /Co-founder of GrooveCore/
      assert_select ".founder__meta", /#{founder.origin}/
      assert_select "a.more-link[href=?][target=_blank][rel=noopener]", founder.soundcloud_url
      assert_select ".founder__crumbs a[href=?]", about_path, text: "About Us"
    end
  end

  test "founder pages link to Instagram next to SoundCloud" do
    {
      "/about/just-seba" => ["https://soundcloud.com/justseba", "https://www.instagram.com/justseba_groovecore/"],
      "/about/tomas" => ["https://soundcloud.com/tomasrdc", "https://www.instagram.com/tomasrdc/"]
    }.each do |path, (soundcloud, instagram)|
      get path

      assert_select ".founder__links a.more-link[href=?][target=_blank][rel=noopener]", soundcloud, text: /SoundCloud/
      assert_select ".founder__links a.more-link[href=?][target=_blank][rel=noopener][aria-label*=Instagram]", instagram, text: /Instagram/
      assert_select "script[type='application/ld+json']", text: /#{Regexp.escape(instagram.gsub("/", "\\/"))}|#{Regexp.escape(instagram)}/
    end
  end

  test "each founder page shows their SoundCloud portrait with alt text, size and WebP sources" do
    Founder.all.each do |founder|
      get founder_path(founder)

      assert_select "figure.founder__figure picture source[type='image/webp'][srcset*='320w'][srcset*='500w'][sizes]"
      assert_select "img.founder__photo[alt=?][width='500'][height='500'][fetchpriority=high]", "Black and white portrait of #{founder.name}", count: 1
      assert_select "img.founder__photo[src*='#{founder.slug}']"
      assert_select "script[type='application/ld+json']", text: /"image":"[^"]*#{founder.slug}[^"]*\.jpg/
    end
  end

  test "founder pages live at clean URLs" do
    assert_equal "/about/just-seba", founder_path(Founder.find_by_slug!("just-seba"))
    assert_equal "/about/tomas", founder_path(Founder.find_by_slug!("tomas"))
  end

  test "founder pages set their own SEO tags and structured data" do
    get "/about/just-seba"

    assert_select "title", "Just Seba, Co-founder of GrooveCore | Underground Electronic Music"
    assert_select "meta[name=description][content*='from San Juan']"
    assert_select "link[rel=canonical][href=?]", "http://www.example.com/about/just-seba"
    assert_select "meta[property='og:url'][content=?]", "http://www.example.com/about/just-seba"
    assert_select "script[type='application/ld+json']", text: /"@type":"ProfilePage"/
    assert_select "script[type='application/ld+json']", text: /"@type":"BreadcrumbList"/
    assert_select "script[type='application/ld+json']", text: /"@type":"Person"/
  end

  test "the About Us nav link marks founder pages as part of that section" do
    get "/about/tomas"

    assert_select "nav a[href=?][aria-current=true]", about_path
    assert_select "nav a[aria-current]", count: 1
  end

  test "founder pages show the sessions credited to that founder" do
    Session.delete_all
    Session.create!(title: "Seba Set", artist: "JUST SEBA", reposted: true, soundcloud_url: "https://soundcloud.com/justseba/set")
    Session.create!(title: "Tomas Set", artist: "Tomas", soundcloud_url: "https://soundcloud.com/tomasrdc/set")

    get "/about/just-seba"

    assert_select ".founder__sessions .session-list__title", count: 1
    assert_select ".session-list__title", text: "Seba Set"
    assert_select ".session-list__title", text: "Tomas Set", count: 0
  end

  test "founder pages play their own SoundCloud tracks too, without repost labels" do
    Session.delete_all
    Session.create!(title: "Own Track", owner_slug: "tomas", soundcloud_url: "https://soundcloud.com/tomasrdc/own")
    Session.create!(title: "Credited", artist: "Tomas", reposted: true, soundcloud_url: "https://soundcloud.com/tomasrdc/c")

    get "/about/tomas"

    assert_select ".founder__sessions .session-list__item", count: 2
    assert_select "iframe[data-src*='tomasrdc']", count: 2
    assert_select ".session-list__meta", text: /Reposted/, count: 0
  end

  test "a founder's own tracks stay out of the GrooveCore sessions lists" do
    Session.delete_all
    Session.create!(title: "Tomas Own", owner_slug: "tomas", soundcloud_url: "https://soundcloud.com/tomasrdc/own")

    get sessions_path
    assert_select ".session-list__item", count: 0

    get root_path
    assert_select ".session-list__item", count: 0
  end

  test "Tomas's page has his bio, in the third person" do
    get "/about/tomas"

    assert_select ".founder__bio p", count: 4
    assert_select ".founder__bio", text: /Tomas Rodriguez Cayo/
    assert_select ".founder__bio", text: /Bedrock Records/
    assert_select ".founder__bio", text: /GrooveCore/
    assert_select ".founder__bio", text: /\b(we|our|us)\b/i, count: 0
    assert_select "meta[name=description][content*='melodic house and techno']"
  end

  test "Just Seba's page has his bio, told as a story in the third person" do
    get "/about/just-seba"

    assert_select ".founder__bio p", count: 5
    assert_select ".founder__bio", text: /San Juan/
    assert_select ".founder__bio", text: /age of 13/
    assert_select ".founder__bio", text: /In 2015/
    assert_select ".founder__bio", text: /since 2017/
    assert_select ".founder__bio", text: /co-founded GrooveCore/
    assert_select ".founder__bio", text: /rooted in techno/
    assert_select ".founder__bio", text: /disco touches/
    assert_select ".founder__bio", text: /A Just Seba set is built up/
    assert_select ".founder__bio", text: /vinyl/
    assert_select ".founder__bio", text: /vinyl DJ/, count: 0
    assert_select ".founder__bio", text: /two hours/, count: 0
    assert_select ".founder__bio", text: /\b(we|our|us)\b/i, count: 0
    assert_select "meta[name=description][content*='techno and vinyl DJ']"
  end

  test "a founder without sessions or a bio gets a clean page" do
    Session.delete_all
    bare = Founder.new(slug: "tomas", name: "Tomas", origin: "Córdoba, Argentina", soundcloud_url: "https://soundcloud.com/tomasrdc")

    Founder.stub(:find_by_slug!, bare) { get "/about/tomas" }

    assert_response :success
    assert_select ".founder__sessions", count: 0
    assert_select ".founder__bio", count: 0
    assert_select ".founder__links a[href*='instagram']", count: 0
  end

  test "an unknown founder is a 404" do
    assert_raises(ActiveRecord::RecordNotFound) { get "/about/nobody" }
  end
end
