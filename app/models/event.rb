class Event < ApplicationRecord
  HOMEPAGE_LIMIT = 5

  has_many :past_events, dependent: :destroy

  # Events shown publicly, newest first. There is no date to sort by yet, so
  # the most recently added event appears at the top.
  scope :listed, -> { where(listed: true).order(created_at: :desc, id: :desc) }
end
