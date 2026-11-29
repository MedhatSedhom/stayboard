require "rails_helper"

RSpec.describe PriceCalculator do
  let(:unit) { build(:unit, nightly_rate_cents: 10_000) }

  it "charges the base rate on weekdays plus cleaning" do
    monday = Date.new(2030, 6, 3)
    result = described_class.new(unit:, check_in: monday, check_out: monday + 3).breakdown
    expect(result).to include(nights: 3, nightly_cents: 30_000, discount_cents: 0, total_cents: 34_500)
  end

  it "adds a 20% surcharge on Friday and Saturday nights" do
    friday = Date.new(2030, 6, 7)
    expect(described_class.new(unit:, check_in: friday, check_out: friday + 2).total_cents).to eq(24_000 + 4_500)
  end

  it "gives a 10% discount for stays of 7 nights or more" do
    monday = Date.new(2030, 6, 3)
    result = described_class.new(unit:, check_in: monday, check_out: monday + 7).breakdown
    expect(result[:nightly_cents]).to eq(74_000)
    expect(result[:discount_cents]).to eq(7_400)
    expect(result[:total_cents]).to eq(74_000 - 7_400 + 4_500)
  end
end
