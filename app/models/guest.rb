# The guest DJs who have played for GrooveCore, shown on the homepage and at
# /guests. Plain Ruby, like Founder: the line-ups come from the GrooveCore
# Instagram posts and are edited in code.
#
# To add a night, add it to NIGHTS with its line-up (founders are left out).
# A guest only needs a PROFILES entry for an origin, a note or an Instagram link.
class Guest
  HOMEPAGE_LIMIT = 12

  # `month_only: true` when the flyer's exact date is not known: it is then
  # shown as "Sep 2026" and `date` is the first of that month.
  Night = Struct.new(:date, :series, :venue, :city, :event_slug, :lineup, :month_only, keyword_init: true) do
    # "Sep 2026" or "3 Aug 2025"
    def label
      date.strftime(month_only ? "%b %Y" : "%-d %b %Y")
    end

    # Machine-readable value for <time datetime>.
    def datetime
      date.strftime(month_only ? "%Y-%m" : "%F")
    end

    # "GrooveCore Sundays @ Lucky Cat, Darlinghurst"
    def place
      "#{series} @ #{venue}, #{city}"
    end
  end

  LUCKY_CAT = { series: "GrooveCore Sundays", venue: "Lucky Cat", city: "Darlinghurst",
                event_slug: "groovecore-sundays-the-lucky-cat" }.freeze
  # The 2026 Friday nights at Lucky Cat, from Just Seba's Instagram. There is
  # no event page for them yet.
  FRIDAYS = { series: "GrooveCore", venue: "Lucky Cat", city: "Darlinghurst" }.freeze
  KALYX = { series: "Break The Monotony", venue: "Kalyx Culture", city: "Randwick",
            event_slug: "groovecore-presents-break-the-monotony-kalyx-culture" }.freeze

  NIGHTS = [
    Night.new(date: Date.new(2024, 8, 17), **KALYX, lineup: ["Ger Atelman"]),
    Night.new(date: Date.new(2024, 8, 30), **KALYX, lineup: ["Ger Atelman", "Emanuel Benegas", "LEOW"]),
    Night.new(date: Date.new(2024, 11, 10), series: "Grooves del Sol", venue: "BeerDeLuxe", city: "Albury",
              event_slug: "groovecore-grooves-del-sol-kevin-di-serna",
              lineup: ["Kevin Di Serna", "Bodai", "Matias Recalde", "Agus Aranibaar"]),
    Night.new(date: Date.new(2025, 2, 1), series: "GrooveCore Showcase", venue: "The Globe", city: "Albury",
              event_slug: "groovecore-showcase-the-globe", lineup: ["Monamour", "Tomas (La Solar)", "Juan", "Pascu"]),
    Night.new(date: Date.new(2025, 4, 13), **LUCKY_CAT, lineup: ["Chic Daddy", "jed.eye"]),
    Night.new(date: Date.new(2025, 5, 4), **LUCKY_CAT, lineup: ["Deeper Rhythms"]),
    Night.new(date: Date.new(2025, 5, 11), **LUCKY_CAT, lineup: ["Jimmy Brus"]),
    Night.new(date: Date.new(2025, 5, 18), **LUCKY_CAT, lineup: ["Kurt Gulgar", "Fran Nastri"]),
    Night.new(date: Date.new(2025, 5, 25), **LUCKY_CAT, lineup: ["Scorpio", "Dimetrodon"]),
    Night.new(date: Date.new(2025, 6, 8), **LUCKY_CAT, lineup: ["Chic Daddy", "Pull Up To The Bumper", "Matt Trousdale"]),
    Night.new(date: Date.new(2025, 6, 15), **LUCKY_CAT, lineup: ["Adrian Falk", "Pastel Autumn"]),
    Night.new(date: Date.new(2025, 6, 22), **LUCKY_CAT, lineup: ["Rezi Mazi", "Chic Daddy", "Sol Michael"]),
    Night.new(date: Date.new(2025, 6, 29), **LUCKY_CAT, lineup: ["Ama G", "Jimmy Brus", "Scorpio"]),
    Night.new(date: Date.new(2025, 7, 6), **LUCKY_CAT, lineup: ["Deeper Rhythms", "Sonny Fielding", "Kurt Gulgar"]),
    Night.new(date: Date.new(2025, 7, 20), **LUCKY_CAT, lineup: ["Ben Neat", "Megan X", "Sol Michael"]),
    Night.new(date: Date.new(2025, 7, 27), **LUCKY_CAT, lineup: ["Raverey", "Scorpio"]),
    Night.new(date: Date.new(2025, 8, 3), **LUCKY_CAT, lineup: ["Chic Daddy"]),
    Night.new(date: Date.new(2025, 8, 31), **LUCKY_CAT, lineup: ["DonFe"]),
    # Flyers bill Chic Daddy as "Damien Aloysius" on the 2026 nights.
    Night.new(date: Date.new(2026, 8, 14), **FRIDAYS, lineup: ["Miguel Fuentes", "Chic Daddy", "Scorpio"]),
    Night.new(date: Date.new(2026, 8, 21), **FRIDAYS,
              lineup: ["DonFe", "Miguel Fuentes", "Bbq Baz", "Chic Daddy", "Scorpio"]),
    Night.new(date: Date.new(2026, 9, 1), month_only: true, **FRIDAYS, lineup: ["Damo Perry", "Bbq Baz", "Belena"])
  ].freeze

  LA_SOLAR = { origin: "Albury", note: "From the La Solar crew." }.freeze
  OLD_SCHOOL = "An old school Sydney selector.".freeze

  PROFILES = {
    "Kevin Di Serna" => { origin: "Argentina", instagram: "kevindiserna",
                          note: "One of Argentina's most respected DJs and producers, known for a deep, melodic and " \
                                "emotional sound that has reached stages like Tomorrowland. A four-hour extended set " \
                                "on his Australian tour." },
    "Bodai" => { instagram: "bodai_sound", note: "Opened for Kevin Di Serna on his Australian tour." },
    "Matias Recalde" => { origin: "Argentina", instagram: "matiasrecald" },
    "Agus Aranibaar" => { origin: "Argentina", instagram: "agus.aranibaar" },
    "Jimmy Brus" => { instagram: "jimmyjamesbrus", note: "A deep-rooted house music legend." },
    "Deeper Rhythms" => { origin: "Sydney", note: "Darcy Doogan, a local DJ and a true house head." },
    "Kurt Gulgar" => { instagram: "kurtgulgar" },
    "Fran Nastri" => { instagram: "frannastri" },
    "Sonny Fielding" => { instagram: "sonny.fielding" },
    "jed.eye" => { instagram: "jed.eye" },
    "DonFe" => { origin: "Chile" },
    "Chic Daddy" => { note: "Also billed as Damien Aloysius." },
    "Miguel Fuentes" => {},
    "Bbq Baz" => { instagram: "adriandebari" },
    "Damo Perry" => { instagram: "perrydamo" },
    "Belena" => { instagram: "belenaroveri" },
    "Ger Atelman" => { origin: "Argentina", note: "Part of the Argentinian progressive house scene in Sydney." },
    "Emanuel Benegas" => { origin: "Argentina", note: "Part of the Argentinian progressive house scene in Sydney." },
    "LEOW" => { origin: "Brazil" },
    "Monamour" => LA_SOLAR,
    "Tomas (La Solar)" => LA_SOLAR.merge(note: "From the La Solar crew, not to be confused with our own Tomas. Played back to back with Juan."),
    "Juan" => LA_SOLAR.merge(note: "From the La Solar crew. Played back to back with Tomas."),
    "Pascu" => LA_SOLAR,
    "Ben Neat" => { note: OLD_SCHOOL },
    "Megan X" => { note: OLD_SCHOOL },
    "Sol Michael" => { note: OLD_SCHOOL }
  }.freeze

  attr_reader :name, :origin, :note, :nights

  def initialize(name:, nights:, origin: nil, instagram: nil, note: nil)
    @name = name
    @nights = nights.sort_by(&:date).reverse
    @origin = origin
    @instagram = instagram
    @note = note
  end

  # Most recent guest first, like the events ("last in, first shown").
  def self.all
    @all ||= NIGHTS.flat_map { |night| night.lineup.map { |name| [name, night] } }
                   .group_by(&:first)
                   .map { |name, pairs| new(name: name, nights: pairs.map(&:last), **PROFILES.fetch(name, {})) }
                   .sort_by { |guest| [-guest.last_night.date.jd, guest.name.downcase] }
                   .freeze
  end

  def self.event_slugs
    NIGHTS.map(&:event_slug).compact.uniq
  end

  # Anchor on the Guests page (/guests#chic-daddy).
  def slug
    name.parameterize
  end

  def last_night
    nights.first
  end

  # Nights grouped by where they were, most recent first:
  # [[night, [nights]], ...] with `night` the latest one at that place.
  def nights_by_place
    nights.group_by(&:place).map { |_place, list| [list.first, list] }
  end

  def instagram_handle
    @instagram
  end

  def instagram_url
    "https://www.instagram.com/#{@instagram}/" if @instagram
  end
end
