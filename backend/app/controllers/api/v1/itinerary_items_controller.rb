module Api
  module V1
    class ItineraryItemsController < ApplicationController
      before_action :set_itinerary
      before_action :set_itinerary_item, only: [:update, :destroy]

      # POST /api/v1/itineraries/:itinerary_id/itinerary_items
      def create
        @item = @itinerary.itinerary_items.new(item_params)
        if @item.save
          render json: @item, status: :created
        else
          render json: @item.errors, status: :unprocessable_entity
        end
      end

      # PUT /api/v1/itineraries/:itinerary_id/itinerary_items/:id
      def update
        if @itinerary_item.update(item_params)
          render json: @itinerary_item
        else
          render json: @itinerary_item.errors, status: :unprocessable_entity
        end
      end

      # DELETE /api/v1/itineraries/:itinerary_id/itinerary_items/:id
      def destroy
        @itinerary_item.destroy
        render json: { message: "Item removed from itinerary" }
      end

      private

      def set_itinerary
        @itinerary = Itinerary.find(params[:itinerary_id])
      end

      def set_itinerary_item
        @itinerary_item = @itinerary.itinerary_items.find(params[:id])
      end

      def item_params
        params.require(:itinerary_item).permit(:item_type, :item_id, :day_number, :time, :notes)
      end
    end
  end
end
