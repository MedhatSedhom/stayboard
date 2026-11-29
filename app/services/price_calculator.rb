# Calculates the price of a stay: nightly rate, weekend surcharge,
# a long-stay discount and a flat cleaning fee.
class PriceCalculator
  WEEKEND_SURCHARGE = 0.20
  LONG_STAY_NIGHTS = 7
  LONG_STAY_DISCOUNT = 0.10
  CLEANING_FEE_CENTS = 4_500

  def initialize(unit:, check_in:, check_out:)
    @unit = unit
    @check_in = check_in
    @check_out = check_out
  end

  def total_cents
    breakdown[:total_cents]
  end

  def breakdown
    nightly = (@check_in...@check_out).sum { |date| rate_for(date) }
    discount = nights >= LONG_STAY_NIGHTS ? (nightly * LONG_STAY_DISCOUNT).round : 0
    {
      nights: nights,
      nightly_cents: nightly,
      discount_cents: discount,
      cleaning_fee_cents: CLEANING_FEE_CENTS,
      total_cents: nightly - discount + CLEANING_FEE_CENTS
    }
  end

  private

  def nights
    (@check_out - @check_in).to_i
  end

  def rate_for(date)
    base = @unit.nightly_rate_cents
    date.friday? || date.saturday? ? (base * (1 + WEEKEND_SURCHARGE)).round : base
  end
end
