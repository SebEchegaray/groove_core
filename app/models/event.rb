class Event < ApplicationRecord
  HOMEPAGE_LIMIT = 5

  # Hero images are cropped to 16:9 around the most interesting area, converted
  # to WebP and stripped of metadata (phone photos carry GPS data). Skipping
  # the default post-resize sharpening roughly halves file size on grainy
  # night photos. Widths feed the <img> srcset.
  HERO_WIDTHS = [640, 1280, 1920].freeze
  # Desktop shows the image in the right half of the screen, which is close to
  # square, so it gets its own 1:1 crops instead of cropping the 16:9 ones.
  SIDE_WIDTHS = [640, 960, 1440].freeze
  HERO_CROP = { crop: :attention, sharpen: false }.freeze
  HERO_SAVER = { quality: 65, effort: 6, smart_subsample: true, strip: true }.freeze

  has_many :past_events, dependent: :destroy

  has_one_attached :hero_image do |attachable|
    HERO_WIDTHS.each do |width|
      attachable.variant :"hero_#{width}",
                         resize_to_fill: [width, width * 9 / 16, HERO_CROP],
                         format: :webp, saver: HERO_SAVER
    end
    SIDE_WIDTHS.each do |width|
      attachable.variant :"side_#{width}",
                         resize_to_fill: [width, width, HERO_CROP],
                         format: :webp, saver: HERO_SAVER
    end
    attachable.variant :social, resize_to_fill: [1200, 630, HERO_CROP],
                                format: :jpeg, saver: { quality: 80, interlace: true, strip: true }
  end

  # Events shown publicly, highest position first. New events get the next
  # position, so the most recently added one appears at the top.
  scope :listed, -> { where(listed: true).order(position: :desc, id: :desc) }

  before_validation :generate_slug, on: :create
  before_create { self.position ||= (Event.maximum(:position) || 0) + 1 }

  validates :slug, presence: true, uniqueness: true

  def self.hero_variant_names
    HERO_WIDTHS.map { |width| :"hero_#{width}" } + SIDE_WIDTHS.map { |width| :"side_#{width}" } + [:social]
  end

  # URLs use the slug (/events/groovecore-angel-bar). It is set once when the
  # event is created and kept if the title changes later, so links don't break.
  def to_param
    slug
  end

  # Finds an event from an old-style URL such as "9" or "9-groovecore-angel-bar".
  def self.find_by_legacy_param(param)
    find_by(id: Regexp.last_match(1)) if param.to_s =~ /\A(\d+)(?:-.*)?\z/
  end

  # Copies an image from the bucket's Images/ folder into the hero image and
  # generates every variant up front, so the first visitor doesn't wait.
  def import_hero_image(filename)
    return if hero_image.attached? && hero_image.filename.to_s == filename

    object = ActiveStorage::Blob.service.bucket.object("Images/#{filename}")
    hero_image.attach(io: StringIO.new(object.get.body.read), filename: filename)
    process_hero_variants
  end

  def process_hero_variants
    self.class.hero_variant_names.each { |name| hero_image.variant(name).processed }
  end

  private

  def generate_slug
    return if slug.present?

    base = title.to_s.parameterize.presence || "event"
    candidate = base
    suffix = 2
    while Event.exists?(slug: candidate)
      candidate = "#{base}-#{suffix}"
      suffix += 1
    end
    self.slug = candidate
  end
end
