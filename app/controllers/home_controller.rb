class HomeController < ApplicationController
  def index
    @events = Event.listed.limit(Event::HOMEPAGE_LIMIT)
  end
end
