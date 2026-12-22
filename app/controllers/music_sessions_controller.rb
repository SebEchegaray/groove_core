# Public list of the SoundCloud sessions at /sessions. (SessionsController is
# the login form.)
class MusicSessionsController < ApplicationController
  def index
    @sessions = Session.playable
  end
end
