module Api
  module V1
    class AttractionsController < ApplicationController
      before_action :set_attraction, only: [:show, :update, :destroy]

      def index
        @attractions = Attraction.all
        render json: @attractions
      end

      def show
        render json: @attraction
      end

      def create
        @attraction = Attraction.new(attraction_params)
        if @attraction.save
          render json: @attraction, status: :created
        else
          render json: @attraction.errors, status: :unprocessable_entity
        end
      end

      def update
        if @attraction.update(attraction_params)
          render json: @attraction
        else
          render json: @attraction.errors, status: :unprocessable_entity
        end
      end

      def destroy
        @attraction.destroy
        render json: { message: "Attraction deleted" }
      end

      private

      def set_attraction
        @attraction = Attraction.find(params[:id])
      end

      def attraction_params
        params.require(:attraction).permit(:destination_id, :name, :category, :description, :ticket_price, :opening_hours, :latitude, :longitude)
      end
    end
  end
end
