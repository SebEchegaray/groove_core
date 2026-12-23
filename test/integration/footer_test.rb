require "test_helper"

class FooterTest < ActionDispatch::IntegrationTest
  def pages
    [root_path, events_path, sessions_path, about_path, founder_path(Founder.all.first)]
  end

  test "every page has a footer after the main content, with the Instagram and SoundCloud links" do
    pages.each do |path|
      get path

      assert_select "main ~ footer.site-footer", count: 1
      assert_select "footer a[href='https://www.instagram.com/groove_core/'][target=_blank][rel=noopener][aria-label*=Instagram]", text: /Instagram/
      assert_select "footer a[href='https://soundcloud.com/groove_core'][target=_blank][rel=noopener][aria-label*=SoundCloud]", text: /SoundCloud/
      assert_select "footer nav[aria-label]", count: 1
    end
  end

  test "the footer carries the Crafted by Vita mark" do
    get root_path

    assert_select "footer p.site-footer__credit span.site-footer__crafted", "Crafted by"
    assert_select "footer a.site-footer__vita[href='https://www.vitasoftwaredevelopment.com'][target=_blank][rel=noopener]", "Vita Software Development"
  end

  test "the credit sits on the left and the social links on the right, on one line, without a top border" do
    get root_path

    assert_select "footer .site-footer__inner > .site-footer__credit:first-child"
    assert_select "footer .site-footer__inner > .site-footer__social:last-child"

    css = Rails.application.assets["application.css"].to_s
    assert_match(/\.site-footer__inner\s*\{[^}]*justify-content:\s*center/m, css)
    assert_match(/\.site-footer__inner\s*\{[^}]*space-between/m, css)
    assert_match(/\.site-footer\s*\{[^}]*\}/m, css)
    assert_no_match(/\.site-footer\s*\{[^}]*border-top/m, css)
  end

  test "the credit uses the Vita trademark fonts: Caveat for Crafted by, Barlow 500 for the link" do
    css = Rails.application.assets["application.css"].to_s

    assert_match(/\.site-footer__crafted\s*\{[^}]*font-family:\s*"Caveat"[^}]*font-weight:\s*400/m, css)
    assert_match(/\.site-footer__vita\s*\{[^}]*font-family:\s*"Barlow"[^}]*font-weight:\s*500/m, css)
  end

  test "the footer has only the two social links" do
    get root_path

    assert_select "footer a.site-footer__link", count: 2
  end

  test "the Organization structured data lists Instagram and SoundCloud" do
    get root_path

    assert_select "script[type='application/ld+json']", text: /instagram\.com\\?\/groove_core/
    assert_select "script[type='application/ld+json']", text: /soundcloud\.com\\?\/groove_core/
  end

  test "Caveat and Barlow are self-hosted for the Vita mark" do
    css = Rails.application.assets["application.css"].to_s

    assert_match(/@font-face\s*\{[^}]*font-family:\s*"?Caveat"?[^}]*caveat-ascii-400-[0-9a-f]+\.woff2/m, css)
    assert_match(/@font-face\s*\{[^}]*font-family:\s*"?Barlow"?[^}]*font-weight:\s*500[^}]*barlow-latin-500-[0-9a-f]+\.woff2/m, css)
    assert_match(/font-display:\s*swap/, css)
    assert_no_match(/fonts\.googleapis\.com/, css)
    assert Rails.root.join("app/assets/fonts/caveat-ascii-400.woff2").exist?
    assert Rails.root.join("app/assets/fonts/barlow-latin-500.woff2").exist?
  end

  test "the footer sits at the bottom of short pages" do
    css = Rails.application.assets["application.css"].to_s

    assert_match(/body\s*\{[^}]*display:\s*flex[^}]*flex-direction:\s*column/m, css)
    assert_match(/main\s*\{[^}]*flex:\s*1 0 auto/m, css)
  end
end
