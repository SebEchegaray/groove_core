class Event < ApplicationRecord
  has_many :past_events, dependent: :destroy
end
