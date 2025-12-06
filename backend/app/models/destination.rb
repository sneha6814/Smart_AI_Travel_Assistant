class Destination < ApplicationRecord
  has_many :hotels, dependent: :destroy
  has_many :restaurants, dependent: :destroy
  has_many :attractions, dependent: :destroy
  has_many :itineraries, dependent: :destroy
end
