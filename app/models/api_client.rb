class ApiClient < ApplicationRecord
  validates :name, presence: true
  validates :token_digest, presence: true, uniqueness: true

  # Returns [client, plain_token]. Only the SHA256 digest is stored.
  def self.issue!(name:)
    token = SecureRandom.hex(24)
    [ create!(name:, token_digest: digest(token)), token ]
  end

  def self.authenticate(token)
    return if token.blank?

    find_by(token_digest: digest(token))
  end

  def self.digest(token)
    Digest::SHA256.hexdigest(token)
  end
end
