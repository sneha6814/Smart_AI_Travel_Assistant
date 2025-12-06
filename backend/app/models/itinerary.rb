# app/models/itinerary.rb
class Itinerary < ApplicationRecord
  belongs_to :user
  belongs_to :destination
  has_many :itinerary_items, dependent: :destroy
  accepts_nested_attributes_for :itinerary_items

  before_create :calculate_total_budget

  private

  def calculate_total_budget
    hotel_cost = itinerary_items.where(item_type: 'hotel').sum do |i|
      i.item.price_per_night || 0
    end

    restaurant_cost = itinerary_items.where(item_type: 'restaurant').sum do |i|
      i.item.average_cost || 0
    end

    attraction_cost = itinerary_items.where(item_type: 'attraction').sum do |i|
      i.item.ticket_price || 0
    end

    # Add a small buffer for miscellaneous expenses
    self.total_budget = hotel_cost + restaurant_cost + attraction_cost + rand(50..200)
  end
end
