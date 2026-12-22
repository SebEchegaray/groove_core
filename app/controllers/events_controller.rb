class EventsController < ApplicationController
  def index
    @events = Event.listed
  end

  def show
    events = Event.listed.with_attached_hero_image
    @event = events.find_by(slug: params[:id])
    return if @event

    # Old-style URLs (/events/9 or /events/9-groovecore-...) redirect to the slug.
    legacy = Event.find_by_legacy_param(params[:id])
    raise ActiveRecord::RecordNotFound unless legacy&.listed?

    redirect_to legacy, status: :moved_permanently
  end

  def new
    @event = Event.new
  end

  def create
    @event = Event.new(event_params)

    if @event.save
      redirect_to events_path, notice: "Event was successfully created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  def event_params
    params.require(:event).permit(:title, :description, :dj_lineup, :event_date, :location, :ticket_price)
  end
end
