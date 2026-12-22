class HomeController < ApplicationController
  def index
    @events = Event.listed.limit(Event::HOMEPAGE_LIMIT)
    @sessions = Session.playable.limit(Session::HOMEPAGE_LIMIT)
  end
end
