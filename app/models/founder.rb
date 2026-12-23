# The two GrooveCore founders, shown on the About Us page and on a page each
# (/about/just-seba, /about/tomas). Plain Ruby on purpose: there are only two,
# and the content is edited in code. To add more to a profile, fill in `bio`
# (one string per paragraph) here.
class Founder
  attr_reader :slug, :name, :origin, :soundcloud_url, :bio

  def initialize(slug:, name:, origin:, soundcloud_url:, bio: [])
    @slug = slug
    @name = name
    @origin = origin
    @soundcloud_url = soundcloud_url
    @bio = bio
  end

  ALL = [
    new(slug: "just-seba", name: "Just Seba", origin: "San Juan, Argentina",
        soundcloud_url: "https://soundcloud.com/justseba"),
    new(slug: "tomas", name: "Tomas", origin: "Córdoba, Argentina",
        soundcloud_url: "https://soundcloud.com/tomasrdc")
  ].freeze

  def self.all
    ALL
  end

  def self.find_by_slug!(slug)
    all.find { |founder| founder.slug == slug } || raise(ActiveRecord::RecordNotFound, "No founder #{slug.inspect}")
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
    "#{name}, from #{origin}, co-founded GrooveCore, a strictly underground electronic music label started in Melbourne."
  end

  # Everything playable on their page: their own SoundCloud tracks, plus the
  # GrooveCore sessions credited to them.
  def sessions
    Session.for_founder(self)
  end
end
