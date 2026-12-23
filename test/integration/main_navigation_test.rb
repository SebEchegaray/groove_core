require "test_helper"

class MainNavigationTest < ActionDispatch::IntegrationTest
  test "the navbar lists Home, Events, Sessions, Guests and About Us, in that order" do
    get root_path

    assert_select "nav.main-nav[aria-label=Main] .main-nav__item a", count: 5
    labels = css_select("nav.main-nav .main-nav__item a").map { |a| a.text.strip }
    assert_equal ["Home", "Events", "Sessions", "Guests", "About Us"], labels
    assert_select "nav.main-nav a[href=?]", guests_path, text: "Guests"
  end

  test "the Guests nav link is highlighted on the Guests page only" do
    get guests_path

    assert_select "nav.main-nav a[href=?][aria-current=page]", guests_path, text: "Guests"
    assert_select "nav.main-nav a[aria-current]", count: 1
  end

  test "the menu button is a labelled, collapsed toggle that controls the list of links" do
    get root_path

    assert_select "nav.main-nav[data-controller=main-nav]"
    assert_select "button.main-nav__toggle[type=button][aria-expanded=false][aria-controls=main-nav-list]", text: /Menu/
    assert_select "ul#main-nav-list.main-nav__list a", count: 5
  end
end
