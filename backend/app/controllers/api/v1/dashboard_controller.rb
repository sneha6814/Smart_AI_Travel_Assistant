module Api
  module V1
    class DashboardController < ApplicationController

      def user_dashboard
        render json: {
          destinations: Destination.all.order(:id),
          hotels: Hotel.all.order(:id),
          restaurants: Restaurant.all.order(:id),
          attractions: Attraction.all.order(:id)
        }
      end

      def show
        itinerary = Itinerary.find_by(id: params[:id])

        return render json: { error: "Itinerary not found" }, status: 404 if itinerary.nil?

        items = itinerary.itinerary_items

        total_spent = 0
        daywise = {}

        items.each do |item|
          cost = fetch_item_cost(item)
          total_spent += cost

          daywise[item.day_number] ||= []
          daywise[item.day_number] << item.attributes.merge(cost: cost)
        end

        render json: {
          itinerary_id: itinerary.id,
          total_budget: itinerary.total_budget,
          total_spent: total_spent,
          remaining_budget: itinerary.total_budget - total_spent,
          daywise_items: daywise
        }
      end


      private

      def fetch_item_cost(item)
        case item.item_type
        when "hotel"
          Hotel.find_by(id: item.item_id)&.price_per_night || 0
        when "restaurant"
          Restaurant.find_by(id: item.item_id)&.average_cost || 0
        when "attraction"
          Attraction.find_by(id: item.item_id)&.ticket_price || 0
        else
          0
        end
      end

    end
  end
end
