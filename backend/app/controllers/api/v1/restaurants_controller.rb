module Api
  module V1
    class RestaurantsController < ApplicationController
      before_action :set_restaurant, only: [:show, :update, :destroy]

      def index
        @restaurants = Restaurant.all
        render json: @restaurants
      end

      def show
        render json: @restaurant
      end

      def create
        @restaurant = Restaurant.new(restaurant_params)
        if @restaurant.save
          render json: @restaurant, status: :created
        else
          render json: @restaurant.errors, status: :unprocessable_entity
        end
      end

      def update
        if @restaurant.update(restaurant_params)
          render json: @restaurant
        else
          render json: @restaurant.errors, status: :unprocessable_entity
        end
      end

      def destroy
        @restaurant.destroy
        render json: { message: "Restaurant deleted" }
      end

      private

      def set_restaurant
        @restaurant = Restaurant.find(params[:id])
      end

      def restaurant_params
        params.require(:restaurant).permit(:destination_id, :name, :address, :cuisine_type, :average_cost, :rating, :latitude, :longitude)
      end
    end
  end
end
