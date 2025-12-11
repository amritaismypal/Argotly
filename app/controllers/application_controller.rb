class ApplicationController < ActionController::Base
  # Prevent CSRF attacks by raising an exception.
  # For APIs, you may want to use :null_session instead.
  protect_from_forgery with: :exception

  helper_method :current_user, :logged_in?

  # Get the current logged-in user
  def current_user
    if session[:user_id]
      @current_user ||= User.find_by(id: session[:user_id])
      # Clear stale session if user doesn't exist
      if @current_user.nil?
        reset_session
      end
      @current_user
    end
  end

  # Check if a user is logged in
  def logged_in?
    current_user.present?
  end

  # Require authentication for protected actions
  def require_login
    unless logged_in?
      redirect_to root_path, alert: 'You must be logged in to access this page.'
    end
  end

  # Development-only: Quick sign in as a test user
  def dev_login
    if Rails.env.development?
      # Find or create a test user
      user = User.find_or_create_by!(email: 'test@example.com') do |u|
        u.name = 'Marlee'
      end
      
      session[:user_id] = user.id
      session[:user_name] = user.name
      session[:user_email] = user.email
      session[:user_image] = nil
      
      redirect_to root_path, notice: "Signed in as Marlee"
    else
      head :forbidden
    end
  end

  # Test-only: Set session without redirect (for cucumber tests)
  def test_set_session
    if Rails.env.test?
      user_id = params[:user_id]
      user = User.find(user_id)
      
      session[:user_id] = user.id
      session[:user_name] = user.name
      session[:user_email] = user.email
      session[:user_image] = nil
      
      render plain: "Session set for user #{user.id}", status: :ok
    else
      head :forbidden
    end
  end
end
