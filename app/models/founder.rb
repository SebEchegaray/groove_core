# The two GrooveCore founders, shown on the About Us page and on a page each
# (/about/just-seba, /about/tomas). Plain Ruby on purpose: there are only two,
# and the content is edited in code. To add more to a profile, fill in `bio`
# (one string per paragraph) here.
class Founder
  attr_reader :slug, :name, :origin, :soundcloud_url, :instagram_url, :bio

  # description: optional meta description, otherwise a generic one is used.
  def initialize(slug:, name:, origin:, soundcloud_url:, instagram_url: nil, bio: [], description: nil)
    @slug = slug
    @name = name
    @origin = origin
    @soundcloud_url = soundcloud_url
    @instagram_url = instagram_url
    @bio = bio
    @description = description
  end

  ALL = [
    new(slug: "just-seba", name: "Just Seba", origin: "San Juan, Argentina",
        soundcloud_url: "https://soundcloud.com/justseba",
        instagram_url: "https://www.instagram.com/justseba_groovecore/",
        description: "Just Seba, Argentinian techno and vinyl DJ from San Juan, co-founded GrooveCore, " \
                     "a strictly underground electronic music label started in Melbourne.",
        bio: [
          "Just Seba is an Argentinian DJ from San Juan who first stood behind the decks at the age of 13. " \
          "He grew up surrounded by many different genres of music, and each of them left something in the way " \
          "he plays.",
          "In 2015 he began sharing his sets on SoundCloud, and since 2017 he has been building his DJ career " \
          "in Melbourne. There, together with his friend Tomas, he co-founded GrooveCore.",
          "His sound is rooted in techno, moving through house beats and picking up some disco touches along " \
          "the way. Played on vinyl, it is serious music but never rigid, shaped by records chosen with " \
          "intention and a clear sense of where the night is heading.",
          "A Just Seba set is built up slowly and with purpose. The techno gives it weight, the house beats " \
          "give it movement and the disco touches give it warmth, each transition earning its place in a " \
          "longer story. It is a sound that is never in a hurry, which is why the long set, the one GrooveCore " \
          "is known for, suits him so well.",
          "His BIO (Bring It On) sessions and his sessions for GrooveCore can be heard on SoundCloud."
        ]),
    new(slug: "tomas", name: "Tomas", origin: "Córdoba, Argentina",
        soundcloud_url: "https://soundcloud.com/tomasrdc",
        instagram_url: "https://www.instagram.com/tomasrdc/",
        description: "Tomas, Argentinian melodic house and techno DJ from Córdoba, co-founded GrooveCore, " \
                     "a strictly underground electronic music label started in Melbourne.",
        bio: [
          "Tomas Rodriguez Cayo, known simply as Tomas, is an Argentinian DJ from Córdoba who has been " \
          "immersed in underground electronic music from an early age. Since 2019 he has been making his mark " \
          "on Australia's underground scene, and in Melbourne he co-founded GrooveCore.",
          "His sound is a refined blend of progressive energy and melodic depth, shaped by a wide range of " \
          "influences: the craft of Bedrock Records, the hypnotic minimalism of Minus, the deep landscapes of " \
          "Life & Death, the forward thinking of Innervisions and the melodic power of Systematic Recordings.",
          "A Tomas set is more than a sequence of tracks. It is a journey built with care, where each " \
          "transition tells part of a larger story. House and techno, shaped by melodic elements and deep " \
          "progressions, in an atmosphere that is groovy, immersive and hypnotic.",
          "He is also an audio engineer, growing as an artist both on and off the decks."
        ])
  ].freeze

  def self.all
    ALL
  end

  def self.find_by_slug!(slug)
    all.find { |founder| founder.slug == slug } || raise(ActiveRecord::RecordNotFound, "No founder #{slug.inspect}")
  end

  # Their profiles elsewhere, for structured data (sameAs).
  def profile_urls
    [soundcloud_url, instagram_url].compact
  end

  # Makes `founder_path(founder)` use the slug.
  def to_param
    slug
  end

  # Portrait from their SoundCloud profile, saved in app/assets/images/founders
  # as <slug>.jpg plus <slug>-320.webp and <slug>-500.webp (500x500 square).
  def photo
    "founders/#{slug}.jpg"
  end

  def photo_webp(width)
    "founders/#{slug}-#{width}.webp"
  end

  def photo_alt
    "Black and white portrait of #{name}"
  end

  def title
    "#{name}, Co-founder of GrooveCore | Underground Electronic Music"
  end

  def description
    @description || "#{name}, from #{origin}, co-founded GrooveCore, a strictly underground electronic music label started in Melbourne."
  end

  # Everything playable on their page: their own SoundCloud tracks, plus the
  # GrooveCore sessions credited to them.
  def sessions
    Session.for_founder(self)
  end
end
