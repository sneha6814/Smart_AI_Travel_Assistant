module Api
  module V1
    class SearchController < ApplicationController
      # GET /api/v1/search/destinations?query=&budget_min=&budget_max=
      def destinations
        query = params[:query]
        budget_min = params[:budget_min]
        budget_max = params[:budget_max]

        results = Destination.all
        results = results.where("name ILIKE ?", "%#{query}%") if query.present?
        results = results.where("average_budget >= ?", budget_min) if budget_min.present?
        results = results.where("average_budget <= ?", budget_max) if budget_max.present?

        render json: results
      end

      # GET /api/v1/search/hotels?destination_id=&price_min=&price_max=&rating_min=
      def hotels
        results = Hotel.all
        results = results.where(destination_id: params[:destination_id]) if params[:destination_id].present?
        results = results.where("price_per_night >= ?", params[:price_min]) if params[:price_min].present?
        results = results.where("price_per_night <= ?", params[:price_max]) if params[:price_max].present?
        results = results.where("rating >= ?", params[:rating_min]) if params[:rating_min].present?

        render json: results
      end

      # GET /api/v1/search/restaurants?destination_id=&cuisine=&max_cost=
      def restaurants
        results = Restaurant.all
        results = results.where(destination_id: params[:destination_id]) if params[:destination_id].present?
        results = results.where("cuisine_type ILIKE ?", "%#{params[:cuisine]}%") if params[:cuisine].present?
        results = results.where("average_cost <= ?", params[:max_cost]) if params[:max_cost].present?

        render json: results
      end

      # GET /api/v1/search/attractions?destination_id=&category=
      def attractions
        results = Attraction.all
        results = results.where(destination_id: params[:destination_id]) if params[:destination_id].present?
        results = results.where("category ILIKE ?", "%#{params[:category]}%") if params[:category].present?

        render json: results
      end
    end
  end
end
