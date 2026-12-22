class ShowcasesController < ApplicationController
  def new
    @showcase = Showcase.new
  end

  def create
    @showcase = Showcase.new(showcase_params)

    if @showcase.save
      redirect_to root_path, notice: "Showcase was successfully created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  def showcase_params
    params.require(:showcase).permit(:title, :description, :dj_lineup, :location, :location_link)
  end
end
