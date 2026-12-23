class HomeController < ApplicationController
  after_action -> { SoundcloudSyncJob.enqueue_if_due }, only: :index

  def index
    @events = Event.listed.limit(Event::HOMEPAGE_LIMIT)
    @sessions = Session.playable.limit(Session::HOMEPAGE_LIMIT)
    @guests = Guest.all.first(Guest::HOMEPAGE_LIMIT)
    @founders = Founder.all
  end
end
