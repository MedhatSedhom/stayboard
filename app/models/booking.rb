class Booking < ApplicationRecord
  STATUSES = %w[pending confirmed checked_in checked_out cancelled].freeze
  TRANSITIONS = {
    "pending" => %w[confirmed cancelled],
    "confirmed" => %w[checked_in cancelled],
    "checked_in" => %w[checked_out],
    "checked_out" => [],
    "cancelled" => []
  }.freeze

  belongs_to :unit
  belongs_to :guest
  has_one :property, through: :unit

  validates :check_in, :check_out, presence: true
  validates :status, inclusion: { in: STATUSES }
  validates :guests_count, numericality: { only_integer: true, greater_than: 0 }
  validate :check_out_after_check_in
  validate :within_capacity
  validate :unit_available, if: -> { active? && check_in && check_out && unit }

  before_validation :assign_reference, on: :create
  before_save :calculate_total

  scope :active, -> { where.not(status: "cancelled") }
  # Half-open interval overlap: a stay ending on day X does not clash with one starting on X.
  scope :overlapping, ->(from, to) { where("check_in < ? AND check_out > ?", to, from) }
  scope :arriving_on, ->(date) { active.where(check_in: date) }
  scope :departing_on, ->(date) { active.where(check_out: date) }
  scope :upcoming, -> { active.where(check_in: Date.current..).order(:check_in) }

  def nights
    return 0 unless check_in && check_out

    (check_out - check_in).to_i
  end

  def active?
    status != "cancelled"
  end

  def can_transition_to?(new_status)
    TRANSITIONS.fetch(status, []).include?(new_status.to_s)
  end

  def transition_to!(new_status)
    raise ArgumentError, "Cannot move booking from #{status} to #{new_status}" unless can_transition_to?(new_status)

    update!(status: new_status.to_s)
  end

  def total
    total_cents.to_i / 100.0
  end

  private

  def check_out_after_check_in
    return unless check_in && check_out

    errors.add(:check_out, "must be after check-in") if check_out <= check_in
  end

  def within_capacity
    return unless unit && guests_count

    errors.add(:guests_count, "exceeds unit capacity of #{unit.capacity}") if guests_count > unit.capacity
  end

  def unit_available
    errors.add(:base, "Unit is already booked for these dates") unless unit.available?(check_in, check_out, except: self)
  end

  def assign_reference
    self.reference ||= "SB-#{SecureRandom.alphanumeric(8).upcase}"
  end

  def calculate_total
    self.total_cents = PriceCalculator.new(unit:, check_in:, check_out:).total_cents if unit && nights.positive?
  end
end
