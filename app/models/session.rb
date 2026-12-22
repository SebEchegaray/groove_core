class Session < ApplicationRecord
  HOMEPAGE_LIMIT = 3

  validates :soundcloud_url, uniqueness: true, allow_nil: true
  validates :soundcloud_id, uniqueness: true, allow_nil: true
  validate :soundcloud_url_is_https_soundcloud, if: -> { soundcloud_url.present? }

  # Sessions that can be played, newest first.
  scope :playable, -> { where.not(soundcloud_url: nil).order(Arel.sql("published_at DESC NULLS LAST"), id: :desc) }

  # "1:28:22" or "4:05" for the details line.
  def self.format_duration(milliseconds)
    total = milliseconds.to_i / 1000
    hours, rest = total.divmod(3600)
    minutes, seconds = rest.divmod(60)

    hours.positive? ? format("%d:%02d:%02d", hours, minutes, seconds) : format("%d:%02d", minutes, seconds)
  end

  private

  # The URL ends up in an iframe src, so only accept SoundCloud over https.
  def soundcloud_url_is_https_soundcloud
    uri = URI.parse(soundcloud_url)
    return if uri.scheme == "https" && uri.host&.match?(/\A(www\.)?soundcloud\.com\z/)

    errors.add(:soundcloud_url, "must be an https://soundcloud.com link")
  rescue URI::InvalidURIError
    errors.add(:soundcloud_url, "is not a valid URL")
  end
end
