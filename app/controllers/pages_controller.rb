# Static pages: About Us and a page for each founder.
class PagesController < ApplicationController
  after_action -> { SoundcloudSyncJob.enqueue_if_due }, only: :founder

  def about
    @founders = Founder.all
  end

  def founder
    @founder = Founder.find_by_slug!(params[:slug])
  end
end
