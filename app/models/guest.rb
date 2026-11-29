class Guest < ApplicationRecord
  has_many :bookings, dependent: :restrict_with_error

  normalizes :email, with: ->(e) { e.strip.downcase }

  validates :first_name, :last_name, presence: true
  validates :email, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }

  def full_name
    "#{first_name} #{last_name}"
  end
end
