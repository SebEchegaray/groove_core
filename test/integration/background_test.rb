require "test_helper"

class BackgroundTest < ActionDispatch::IntegrationTest
  def css
    Rails.application.assets["application.css"].to_s
  end

  test "the site has a fixed, full-screen background behind the content" do
    rule = css[/body::before\s*\{[^}]*\}/m]

    assert rule, "expected a body::before rule"
    assert_match(/position:\s*fixed/, rule)
    assert_match(/inset:\s*0/, rule)
    assert_match(/z-index:\s*-1/, rule)
    assert_match(/pointer-events:\s*none/, rule)
    assert_match(/opacity:\s*0?\.3/, rule)
    assert_match(/cover/, rule)
    assert_match(%r{backgrounds/groove-core-bg-[0-9a-f]+\.webp}, rule)
  end

  test "reduced motion gets the still frame" do
    reduced = css[/@media \(prefers-reduced-motion: reduce\)\s*\{\s*body::before\s*\{[^}]*\}/m]

    assert reduced, "expected a reduced-motion body::before rule"
    assert_match(%r{backgrounds/groove-core-bg-still-[0-9a-f]+\.webp}, reduced)
  end

  test "both background files exist and the animated one is a WebP" do
    animated = Rails.root.join("app/assets/images/backgrounds/groove-core-bg.webp")
    still = Rails.root.join("app/assets/images/backgrounds/groove-core-bg-still.webp")

    assert animated.exist?
    assert still.exist?
    assert_equal "RIFF", animated.binread(4)
    assert_equal "WEBP", animated.binread(4, 8)
  end

  test "homepage sections and the Events list sit on a dark surface" do
    assert_match(/\.homepage-section\s*\{[^}]*background-color:\s*rgba\(0,\s*0,\s*0,\s*0?\.75\)/m, css)
    assert_match(/\.surface\s*\{[^}]*background-color:\s*rgba\(0,\s*0,\s*0,\s*0?\.75\)/m, css)

    get events_path
    assert_select "main .surface .event-list, main .surface .event-list__empty"

    get root_path
    assert_select ".surface", count: 0
  end
end
