# Tell OmniAuth what host to use (useful in Codespaces or local development).
# Do NOT force a full_host in production — allow OmniAuth to use the request's host
# (Heroku will provide the correct host via the incoming request).
if Rails.env.development? || Rails.env.test?
  # In development/tests we want a predictable full_host; allow overriding via CODESPACE_URL
    if ENV['CODESPACE_URL'].present?
      OmniAuth.config.full_host = ENV['CODESPACE_URL']
    else
      OmniAuth.config.full_host = "http://localhost:3000"
    end
elsif ENV['CODESPACE_URL'].present?
  # If someone explicitly sets CODESPACE_URL (rare in production), respect it.
    # This block is not needed anymore as we handle it in development.
    # OmniAuth.config.full_host = ENV['CODESPACE_URL']
  elsif Rails.env.production?
    # Preferred: set APP_HOST to the full host (including scheme), e.g.
    #   https://your-app-name.herokuapp.com
    if ENV['APP_HOST'].present?
      OmniAuth.config.full_host = ENV['APP_HOST']
    elsif ENV['HEROKU_APP_NAME'].present?
      OmniAuth.config.full_host = "https://#{ENV['HEROKU_APP_NAME']}.herokuapp.com"
    end
end

# Allow both GET and POST requests to the /auth/:provider endpoint.
# OmniAuth 2+ and omniauth-rails_csrf_protection default to POST-only for security.
# If your app triggers the provider path via a GET link (common in tutorials),
# either change the link to POST (recommended) or allow GET here.
OmniAuth.config.allowed_request_methods = %i[get post]

Rails.application.config.middleware.use OmniAuth::Builder do
  # Allow configuring via environment variables on Heroku (preferred there),
  # fall back to Rails encrypted credentials for local development.
  google_client_id     = ENV['GOOGLE_CLIENT_ID'] || Rails.application.credentials.dig(:google, :client_id)
  google_client_secret = ENV['GOOGLE_CLIENT_SECRET'] || Rails.application.credentials.dig(:google, :client_secret)

  provider :google_oauth2,
           google_client_id,
           google_client_secret,
           {
             scope: 'email,profile',
             prompt: 'select_account'
           }
end
