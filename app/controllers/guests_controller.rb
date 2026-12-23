# The guest DJs who have played for GrooveCore, at /guests.
class GuestsController < ApplicationController
  def index
    @guests = Guest.all
    @events_by_slug = Event.listed.where(slug: Guest.event_slugs).index_by(&:slug)
  end
end
