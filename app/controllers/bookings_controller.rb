class BookingsController < ApplicationController
  def index
    @status = params[:status].presence_in(Booking::STATUSES)
    @bookings = Booking.includes(:guest, unit: :property).order(check_in: :desc)
    @bookings = @bookings.where(status: @status) if @status
  end

  def show
    @booking = Booking.find(params[:id])
  end

  def new
    @booking = Booking.new(unit_id: params[:unit_id], check_in: Date.tomorrow, check_out: Date.tomorrow + 3, guests_count: 2)
    @guest = Guest.new
  end

  def create
    @guest = Guest.find_or_initialize_by(email: guest_params[:email].to_s.strip.downcase)
    @guest.assign_attributes(guest_params.except(:email))
    @booking = Booking.new(booking_params.merge(guest: @guest))

    if save_booking
      redirect_to @booking, notice: "Booking #{@booking.reference} created."
    else
      render :new, status: :unprocessable_content
    end
  end

  def transition
    @booking = Booking.find(params[:id])
    @booking.transition_to!(params.require(:status))
    respond_to do |format|
      format.turbo_stream
      format.html { redirect_to @booking, notice: "Booking is now #{@booking.status.humanize.downcase}." }
    end
  rescue ArgumentError => e
    redirect_to @booking, alert: e.message
  end

  private

  def save_booking
    Booking.transaction do
      # Lock the unit row so two simultaneous requests cannot double-book it.
      Unit.lock.find_by(id: @booking.unit_id)
      @guest.save && @booking.save || raise(ActiveRecord::Rollback)
    end
  end

  def booking_params
    params.require(:booking).permit(:unit_id, :check_in, :check_out, :guests_count)
  end

  def guest_params
    params.require(:guest).permit(:first_name, :last_name, :email, :phone)
  end
end
