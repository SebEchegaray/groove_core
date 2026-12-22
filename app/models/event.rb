class Event < ApplicationRecord
  HOMEPAGE_LIMIT = 5

  has_many :past_events, dependent: :destroy

  # Events shown publicly. There is no date to sort by yet, so they appear in
  # the order they were created.
  scope :listed, -> { where(listed: true).order(:id) }
end
