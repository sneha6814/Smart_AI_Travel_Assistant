class Api::V1::RecommendationsController < ApplicationController
  def destinations
    render json: call_ml_service('destinations')
  end

  def hotels
    render json: call_ml_service('hotels')
  end

  def restaurants
    render json: call_ml_service('restaurants')
  end

  def attractions
    render json: call_ml_service('attractions')
  end

  private

  def call_ml_service(type)
    require 'net/http'
    require 'uri'
    require 'json'

    uri = URI.parse("http://localhost:8000/recommend/#{type}?user_id=#{current_user.id}")
    res = Net::HTTP.get_response(uri)
    JSON.parse(res.body)
  rescue
    []  # fallback
  end
end
