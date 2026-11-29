module Api
  module V1
    class BaseController < ActionController::API
      include ActionController::HttpAuthentication::Token::ControllerMethods

      before_action :authenticate_client!

      rescue_from ActiveRecord::RecordNotFound do
        render json: { error: "not_found" }, status: :not_found
      end
      rescue_from ActionController::ParameterMissing, Date::Error do |e|
        render json: { error: "bad_request", message: e.message }, status: :bad_request
      end

      private

      attr_reader :current_client

      def authenticate_client!
        @current_client = authenticate_with_http_token { |token, _| ApiClient.authenticate(token) }
        render json: { error: "unauthorized" }, status: :unauthorized unless @current_client
      end

      def booking_json(booking)
        {
          reference: booking.reference,
          status: booking.status,
          check_in: booking.check_in,
          check_out: booking.check_out,
          nights: booking.nights,
          guests_count: booking.guests_count,
          total_cents: booking.total_cents,
          currency: "EUR",
          unit: { id: booking.unit_id, name: booking.unit.name, property: booking.unit.property.name },
          guest: { name: booking.guest.full_name, email: booking.guest.email }
        }
      end
    end
  end
end
