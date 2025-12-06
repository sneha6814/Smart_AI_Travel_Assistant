# app/controllers/api/v1/user_interactions_controller.rb
module Api
  module V1
    class UserInteractionsController < ApplicationController
      def create
        ui = UserInteraction.new(user_interaction_params)
        if ui.save
          render json: { message: "Rating saved", user_interaction: ui }, status: :created
        else
          render json: { errors: ui.errors.full_messages }, status: :unprocessable_entity
        end
      end

      private

      def user_interaction_params
        params.require(:user_interaction).permit(:user_id, :item_type, :item_id, :rating)
      end
    end
  end
end
