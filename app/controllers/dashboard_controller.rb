class DashboardController < ApplicationController
  def show
    @today = Date.current
    @arrivals = Booking.arriving_on(@today).includes(:guest, unit: :property)
    @departures = Booking.departing_on(@today).includes(:guest, unit: :property)
    @properties = Property.includes(:units).order(:name)
    @upcoming = Booking.upcoming.includes(:guest, unit: :property).limit(10)
  end
end
