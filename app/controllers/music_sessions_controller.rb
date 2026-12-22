# Public list of the SoundCloud sessions at /sessions. (SessionsController is
# the login form.)
class MusicSessionsController < ApplicationController
  after_action -> { SoundcloudSyncJob.enqueue_if_due }, only: :index

  def index
    @sessions = Session.playable
  end
end
