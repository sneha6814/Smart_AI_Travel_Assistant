# app/services/ml_service_client.rb
require "faraday"
require "json"

class MlServiceClient
  BASE_URL = "http://localhost:8000"  # Your FastAPI ML service

  def self.chatbot_query(message)
    response = Faraday.post("#{BASE_URL}/chatbot/query") do |req|
      req.headers["Content-Type"] = "application/json"
      req.body = { message: message }.to_json
    end

    parse_response(response)
  end

  def self.recommendations(params)
    response = Faraday.post("#{BASE_URL}/recommend") do |req|
      req.headers["Content-Type"] = "application/json"
      req.body = params.to_json
    end

    parse_response(response)
  end

  def self.itinerary(params)
    response = Faraday.post("#{BASE_URL}/itinerary") do |req|
      req.headers["Content-Type"] = "application/json"
      req.body = params.to_json
    end

    parse_response(response)
  end

  private

  def self.parse_response(response)
    if response.success?
      JSON.parse(response.body)
    else
      { error: "ML Service error", status: response.status }
    end
  end
end
