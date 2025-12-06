module Api
  module V1
    class HotelsController < ApplicationController
      before_action :set_hotel, only: [:show, :update, :destroy]

      def index
        @hotels = Hotel.all
        render json: @hotels
      end

      def show
        render json: @hotel
      end

      def create
        @hotel = Hotel.new(hotel_params)
        if @hotel.save
          render json: @hotel, status: :created
        else
          render json: @hotel.errors, status: :unprocessable_entity
        end
      end

      def update
        if @hotel.update(hotel_params)
          render json: @hotel
        else
          render json: @hotel.errors, status: :unprocessable_entity
        end
      end

      def destroy
        @hotel.destroy
        render json: { message: "Hotel deleted" }
      end

      private

      def set_hotel
        @hotel = Hotel.find(params[:id])
      end

      def hotel_params
        params.require(:hotel).permit(:destination_id, :name, :address, :rating, :price_per_night, :amenities, :latitude, :longitude)
      end
    end
  end
end
