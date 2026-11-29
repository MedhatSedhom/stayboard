module Api
  module V1
    class BookingsController < BaseController
      def show
        render json: booking_json(find_booking)
      end

      def create
        attrs = params.require(:booking).permit(:unit_id, :check_in, :check_out, :guests_count,
                                                guest: %i[first_name last_name email phone])
        guest = Guest.find_or_initialize_by(email: attrs.dig(:guest, :email).to_s.strip.downcase)
        guest.assign_attributes(attrs.fetch(:guest, {}).except(:email))
        booking = Booking.new(attrs.except(:guest).merge(guest:))

        saved = Booking.transaction do
          Unit.lock.find_by(id: booking.unit_id)
          (guest.save && booking.save) || raise(ActiveRecord::Rollback)
        end

        if saved
          render json: booking_json(booking), status: :created
        else
          render json: { errors: guest.errors.full_messages + booking.errors.full_messages }, status: :unprocessable_content
        end
      end

      def cancel
        booking = find_booking
        booking.transition_to!(:cancelled)
        render json: booking_json(booking)
      rescue ArgumentError => e
        render json: { error: e.message }, status: :unprocessable_content
      end

      private

      def find_booking
        Booking.includes(:guest, unit: :property).find_by!(reference: params[:reference])
      end
    end
  end
end
