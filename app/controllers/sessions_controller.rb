class SessionsController < ApplicationController
  def new
  end

  def create
    user = User.find_by(username: params.dig(:user, :username))

    if user&.authenticate(params.dig(:user, :password))
      reset_session
      session[:user_id] = user.id
      redirect_to admin_dashboard_path
    else
      flash.now[:alert] = "Invalid username or password"
      render :new, status: :unprocessable_entity
    end
  end
end
