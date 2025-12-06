class Api::V1::ItinerariesController < ApplicationController

  # POST /api/v1/itineraries
  def create
    itinerary = Itinerary.new(itinerary_params)

    if itinerary.save
      render json: { message: "Itinerary created", itinerary: itinerary }, status: :created
    else
      render json: { errors: itinerary.errors.full_messages }, status: :unprocessable_entity
    end
  end

  private

  def itinerary_params
    params.require(:itinerary).permit(
      :user_id,
      :destination_id,
      :start_date,
      :end_date,
      :total_budget,
      itinerary_items_attributes: [
        :day_number,
        :time,
        :item_type,
        :item_id,
        :notes,
        :travel_time_minutes
      ]
    )
  end
end
