require "test_helper"

class GuestTest < ActiveSupport::TestCase
  test "every DJ in a line-up is a guest, once, with all their nights" do
    names = Guest.all.map(&:name)

    assert_equal names.uniq, names
    assert_equal Guest::NIGHTS.flat_map(&:lineup).uniq.sort, names.sort

    chic_daddy = Guest.all.find { |guest| guest.name == "Chic Daddy" }
    assert_equal 6, chic_daddy.nights.size
    assert_equal chic_daddy.nights.map(&:date).sort.reverse, chic_daddy.nights.map(&:date)
  end

  test "guests are ordered by their most recent night" do
    dates = Guest.all.map { |guest| guest.last_night.date }

    assert_equal dates.sort.reverse, dates
    assert_equal ["Bbq Baz", "Belena", "Damo Perry"], Guest.all.first(3).map(&:name).sort
  end

  test "founders are not guests" do
    names = Guest.all.map { |guest| guest.name.downcase }

    Founder.all.each { |founder| assert_not_includes names, founder.name.downcase }
  end

  test "every profile belongs to a guest who played" do
    assert_empty Guest::PROFILES.keys - Guest.all.map(&:name)
  end

  test "Instagram links and slugs" do
    kevin = Guest.all.find { |guest| guest.name == "Kevin Di Serna" }
    donfe = Guest.all.find { |guest| guest.name == "DonFe" }

    assert_equal "https://www.instagram.com/kevindiserna/", kevin.instagram_url
    assert_equal "kevin-di-serna", kevin.slug
    assert_equal "Argentina", kevin.origin
    assert_nil donfe.instagram_url
    assert_equal "Chile", donfe.origin
    assert_equal Guest.all.map(&:slug).uniq, Guest.all.map(&:slug)
  end

  test "jed.eye is named as on the flyers and his Instagram" do
    jed = Guest.all.find { |guest| guest.name == "jed.eye" }

    assert jed
    assert_equal "https://www.instagram.com/jed.eye/", jed.instagram_url
    assert_equal "jed-eye", jed.slug
    assert_nil Guest.all.find { |guest| guest.name == "jed." }
  end

  test "a night reads as series, venue and city" do
    night = Guest::NIGHTS.find { |n| n.date == Date.new(2025, 8, 31) }

    assert_equal "GrooveCore Sundays @ Lucky Cat, Darlinghurst", night.place
  end

  test "the 2026 Friday nights from Just Seba's Instagram" do
    names = %w[Miguel\ Fuentes Bbq\ Baz Damo\ Perry Belena]
    names.each { |name| assert Guest.all.find { |guest| guest.name == name }, "#{name} should be a guest" }

    baz = Guest.all.find { |guest| guest.name == "Bbq Baz" }
    assert_equal "https://www.instagram.com/adriandebari/", baz.instagram_url
    assert_equal ["Sep 2026", "21 Aug 2026"], baz.nights.map(&:label)
    assert_equal ["2026-09", "2026-08-21"], baz.nights.map(&:datetime)

    chic = Guest.all.find { |guest| guest.name == "Chic Daddy" }
    assert_nil Guest.all.find { |guest| guest.name == "Damien Aloysius" }
    assert_match(/Damien Aloysius/, chic.note)
    assert_equal ["GrooveCore @ Lucky Cat, Darlinghurst", "GrooveCore Sundays @ Lucky Cat, Darlinghurst"],
                 chic.nights_by_place.map { |night, _| night.place }
  end

  test "the Albury Showcase lists all of the La Solar locals" do
    globe = Guest::NIGHTS.find { |night| night.date == Date.new(2025, 2, 1) }

    assert_equal ["Monamour", "Tomas (La Solar)", "Juan", "Pascu"], globe.lineup
    assert_not_includes Guest.all.map { |guest| guest.name.downcase }, "tomas"
    assert_equal "Albury", Guest.all.find { |guest| guest.name == "Juan" }.origin
  end

  test "nights are grouped by place" do
    ger = Guest.all.find { |guest| guest.name == "Ger Atelman" }
    kevin = Guest.all.find { |guest| guest.name == "Kevin Di Serna" }

    assert_equal [[Date.new(2024, 8, 30), Date.new(2024, 8, 17)]], ger.nights_by_place.map { |_, list| list.map(&:date) }
    assert_equal ["Grooves del Sol @ BeerDeLuxe, Albury"], kevin.nights_by_place.map { |night, _| night.place }
  end
end
