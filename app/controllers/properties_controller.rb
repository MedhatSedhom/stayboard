class PropertiesController < ApplicationController
  def index
    @properties = Property.includes(:units).order(:name)
  end

  def show
    @property = Property.find(params[:id])
    @units = @property.units.order(:name)
    @bookings = @property.bookings.upcoming.includes(:guest, :unit)
  end
end
