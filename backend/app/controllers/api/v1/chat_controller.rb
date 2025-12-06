# app/controllers/api/v1/chat_controller.rb
module Api
  module V1
    class ChatController < ApplicationController
      protect_from_forgery with: :null_session

      # POST /api/v1/chat
      # body: { message: "...", user_id: 1, session_id: "sess1" }
      def create
        payload = chat_params.to_h
        ml_url = ENV.fetch("ML_SERVICE_URL", "http://localhost:8000") + "/chat"

        begin
          response = MlServiceClient.post(ml_url, payload)
          render json: response, status: :ok
        rescue => e
          Rails.logger.error "ML service error: #{e}"
          render json: { error: "ML service unavailable" }, status: :service_unavailable
        end
      end

      private

      def chat_params
        params.permit(:message, :user_id, :session_id, context: {})
      end
    end
  end
end
