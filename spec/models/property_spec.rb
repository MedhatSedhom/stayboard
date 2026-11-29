require "rails_helper"

RSpec.describe Property do
  it "computes occupancy over a window" do
    property = create(:property)
    unit = create(:unit, property:)
    create(:unit, property:)
    from = Date.new(2030, 6, 1)
    create(:booking, unit:, check_in: from, check_out: from + 5)
    # 5 booked nights out of 2 units * 10 nights
    expect(property.occupancy_rate(from:, to: from + 10)).to eq(25.0)
  end
end
