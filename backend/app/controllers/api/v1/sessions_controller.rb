class Api::V1::SessionsController < ApplicationController
  def create
    # Accept email/password from either params[:user] or params[:session][:user]
    user_params = params[:user] || (params[:session] && params[:session][:user])
    
    user = User.find_by(email: user_params[:email])

    if user&.authenticate(user_params[:password])
      render json: { user: { id: user.id, name: user.name, email: user.email, role: user.role } }
    else
      render json: { error: "Invalid email or password" }, status: :unauthorized
    end
  end
end
