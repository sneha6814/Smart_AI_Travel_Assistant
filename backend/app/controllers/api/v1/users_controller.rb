# app/controllers/api/v1/users_controller.rb
module Api
  module V1
    class UsersController < ApplicationController

      # POST /api/v1/users
      def create
        user = User.new(user_params)
        if user.save
          render json: { user: user, message: "User created successfully" }, status: :created
        else
          render json: { errors: user.errors.full_messages }, status: :unprocessable_entity
        end
      end

      # GET /api/v1/users/:id/profile
      def profile
        user = User.find(params[:id])

        itineraries = user.itineraries.includes(:itinerary_items, :destination).map do |it|
          items_with_rating = it.itinerary_items.map do |item|
            # Find rating for this user and this item
            ui = UserInteraction.find_by(user_id: user.id, item_type: item.item_type, item_id: item.item_id)

            {
              id: item.id,
              day_number: item.day_number,
              time: item.time,
              item_type: item.item_type,
              item_id: item.item_id,
              notes: item.notes,
              travel_time_minutes: item.travel_time_minutes,
              rating: ui&.rating
            }
          end

          {
            id: it.id,
            destination_name: it.destination.name,
            start_date: it.start_date,
            end_date: it.end_date,
            items: items_with_rating
          }
        end

        render json: {
          user: {
            id: user.id,
            name: user.name,
            email: user.email,
            role: user.role,
            created_at: user.created_at
          },
          itineraries: itineraries
        }
      end

      private

      def user_params
        params.require(:user).permit(:name, :email, :password, :role)
      end
    end
  end
end
