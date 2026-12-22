class PastEventsController < ApplicationController
  def index
    @past_events = PastEvent.includes(:event).with_attached_photos
  end
end
