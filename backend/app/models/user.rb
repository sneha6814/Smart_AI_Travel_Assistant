class User < ApplicationRecord
  has_secure_password

  validates :email, presence: true, uniqueness: true
  validates :role, presence: true, inclusion: { in: %w(admin user) }

  has_many :itineraries, dependent: :destroy
  has_many :user_interactions, dependent: :destroy


end

