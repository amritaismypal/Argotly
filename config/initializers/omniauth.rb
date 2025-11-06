# Tell OmniAuth what host to use (needed for GitHub Codespaces / proxies)
OmniAuth.config.full_host = ENV.fetch("CODESPACE_URL", "http://localhost:3000")

# Allow both GET and POST requests to the /auth/:provider endpoint.
# OmniAuth 2+ and omniauth-rails_csrf_protection default to POST-only for security.
# If your app triggers the provider path via a GET link (common in tutorials),
# either change the link to POST (recommended) or allow GET here.
OmniAuth.config.allowed_request_methods = %i[get post]

Rails.application.config.middleware.use OmniAuth::Builder do
  provider :google_oauth2,
           Rails.application.credentials.dig(:google, :client_id),
           Rails.application.credentials.dig(:google, :client_secret),
           {
             scope: 'email,profile',
             prompt: 'select_account'
           }
end
