class Unit < ApplicationRecord
  KINDS = %w[cabin chalet lodge tent apartment].freeze

  belongs_to :property
  has_many :bookings, dependent: :restrict_with_error

  validates :name, presence: true
  validates :kind, inclusion: { in: KINDS }
  validates :capacity, numericality: { only_integer: true, greater_than: 0 }
  validates :nightly_rate_cents, numericality: { only_integer: true, greater_than_or_equal_to: 0 }

  scope :with_capacity, ->(n) { where(capacity: n.to_i..) }
  scope :available_between, lambda { |from, to|
    where.not(id: Booking.active.overlapping(from, to).select(:unit_id))
  }

  def available?(from, to, except: nil)
    scope = bookings.active.overlapping(from, to)
    scope = scope.where.not(id: except.id) if except&.persisted?
    !scope.exists?
  end

  def nightly_rate
    nightly_rate_cents / 100.0
  end
end
