class EventsController < ApplicationController
  def index
    @events = Event.listed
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
