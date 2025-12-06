# app/models/itinerary_detail.rb
class ItineraryDetail < ApplicationRecord
  belongs_to :itinerary

  # Optional fields validations
  validates :day_number, presence: true
  validates :item_type, presence: true
end
