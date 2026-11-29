class Property < ApplicationRecord
  has_many :units, dependent: :destroy
  has_many :bookings, through: :units

  validates :name, :city, :country, presence: true

  def occupancy_rate(from: Date.current, to: Date.current + 30)
    nights_available = units.count * (to - from).to_i
    return 0.0 if nights_available.zero?

    booked = bookings.active.overlapping(from, to).sum do |b|
      ([ b.check_out, to ].min - [ b.check_in, from ].max).to_i
    end
    (booked.to_f / nights_available * 100).round(1)
  end
end
