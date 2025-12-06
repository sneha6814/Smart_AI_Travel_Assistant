module Api
  module V1
    class DestinationsController < ApplicationController
      before_action :set_destination, only: [:show, :update, :destroy]

      # GET /api/v1/destinations
      def index
        @destinations = Destination.all
        render json: @destinations
      end

      # GET /api/v1/destinations/:id
      def show
        render json: @destination
      end

      # POST /api/v1/destinations
      def create
        @destination = Destination.new(destination_params)
        if @destination.save
          render json: @destination, status: :created
        else
          render json: @destination.errors, status: :unprocessable_entity
        end
      end

      # PUT /api/v1/destinations/:id
      def update
        if @destination.update(destination_params)
          render json: @destination
        else
          render json: @destination.errors, status: :unprocessable_entity
        end
      end

      def destroy
        @destination.destroy
        render json: { message: "Destination deleted" }
      end

      private

      def set_destination
        @destination = Destination.find(params[:id])
      end

      def destination_params
        params.require(:destination).permit(:name, :country, :description, :average_budget, :best_season, :latitude, :longitude)
      end
    end
  end
end
