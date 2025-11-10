class SessionsController < ApplicationController
  # OmniAuth callback: /auth/:provider/callback
  def create
    auth = request.env['omniauth.auth']
    Rails.logger.info "OmniAuth callback received. auth present? #{auth.present?}"
    Rails.logger.info "OmniAuth auth keys: #{auth.keys.join(', ')}" if auth.respond_to?(:keys)
    
    # We need validation against missing data
    if auth.blank? || auth.dig('info').blank?
      redirect_to root_path, alert: 'Authentication failed: no data returned.' and return
    end

    email = auth.dig('info', 'email')
    name  = auth.dig('info', 'name') || auth.dig('info', 'nickname')

    # Let's create the user
    user = User.find_or_initialize_by(email: email)
    user.name = name if name.present?
    user.save! if user.changed?

    # Let's initialize the session
    session[:user_id] = user.id

  # Store a few lightweight user details in the session for UI display
  session[:user_name] = user.name
  session[:user_email] = user.email
  session[:user_image] = auth.dig('info', 'image')

    redirect_to root_path, notice: "Signed in as #{user.name || user.email}"
  rescue => e
    Rails.logger.error "SessionsController#create error: #{e.class} - #{e.message}\n#{e.backtrace.join("\n")}" if defined?(Rails)
    redirect_to root_path, alert: 'Authentication error, please try again.'
  end

  def destroy
    session.delete(:user_id)
    session.delete(:user_name)
    session.delete(:user_email)
    session.delete(:user_image)
    redirect_to root_path, notice: 'Signed out successfully.'
  end
end
