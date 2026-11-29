module Api
  module V1
    # GET /api/v1/availability?check_in=2026-07-01&check_out=2026-07-05&guests=4
    class AvailabilityController < BaseController
      def index
        check_in = Date.iso8601(params.require(:check_in))
        check_out = Date.iso8601(params.require(:check_out))
        return render(json: { error: "check_out must be after check_in" }, status: :unprocessable_content) if check_out <= check_in

        units = Unit.includes(:property)
                    .available_between(check_in, check_out)
                    .with_capacity(params.fetch(:guests, 1))
                    .order(:nightly_rate_cents)

        render json: {
          check_in:, check_out:,
          units: units.map do |unit|
            quote = PriceCalculator.new(unit:, check_in:, check_out:).breakdown
            { id: unit.id, name: unit.name, kind: unit.kind, capacity: unit.capacity,
              property: unit.property.name, quote: quote }
          end
        }
      end
    end
  end
end
