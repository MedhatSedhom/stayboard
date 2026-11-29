require "rails_helper"

RSpec.describe Booking do
  let(:unit) { create(:unit, capacity: 4) }
  let(:start) { Date.new(2030, 6, 3) }

  it "assigns a reference and a calculated total" do
    booking = create(:booking, unit:)
    expect(booking.reference).to match(/\ASB-[A-Z0-9]{8}\z/)
    expect(booking.total_cents).to eq(34_500)
  end

  it "rejects check-out on or before check-in" do
    booking = build(:booking, unit:, check_in: start, check_out: start)
    expect(booking).not_to be_valid
    expect(booking.errors[:check_out]).to be_present
  end

  it "rejects more guests than the unit sleeps" do
    expect(build(:booking, unit:, guests_count: 5)).not_to be_valid
  end

  describe "double booking" do
    before { create(:booking, unit:, check_in: start, check_out: start + 4) }

    it "rejects overlapping stays on the same unit" do
      booking = build(:booking, unit:, check_in: start + 2, check_out: start + 6)
      expect(booking).not_to be_valid
      expect(booking.errors[:base]).to include("Unit is already booked for these dates")
    end

    it "allows back-to-back stays (check-out day = next check-in day)" do
      expect(build(:booking, unit:, check_in: start + 4, check_out: start + 6)).to be_valid
    end

    it "allows overlapping stays on a different unit" do
      expect(build(:booking, check_in: start + 1, check_out: start + 3)).to be_valid
    end

    it "ignores cancelled bookings" do
      Booking.last.update!(status: "cancelled")
      expect(build(:booking, unit:, check_in: start + 1, check_out: start + 3)).to be_valid
    end
  end

  describe "status transitions" do
    let(:booking) { create(:booking, unit:) }

    it "follows the allowed lifecycle" do
      booking.transition_to!(:confirmed)
      booking.transition_to!(:checked_in)
      booking.transition_to!(:checked_out)
      expect(booking.reload.status).to eq("checked_out")
    end

    it "refuses invalid jumps" do
      expect { booking.transition_to!(:checked_out) }.to raise_error(ArgumentError)
    end
  end
end
