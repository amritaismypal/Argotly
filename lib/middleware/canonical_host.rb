module Middleware
  class CanonicalHost
  # Redirect any request whose host doesn't match the canonical host
  # (from ENV['APP_HOST'], without scheme) to the canonical host.
  # Example: if APP_HOST=https://peaceful-gorge-71255.herokuapp.com
  # and request.host is peaceful-gorge-71255-a099d38c9817.herokuapp.com,
  # a 301 redirect will be returned to https://peaceful-gorge-71255.herokuapp.com<fullpath>

  def initialize(app)
    @app = app
    @app_host = ENV['APP_HOST']
    # normalized host string without scheme
    @canonical_host = @app_host&.sub(%r{https?://}, '')
  end

  def call(env)
    return @app.call(env) unless @canonical_host.present?

    req = Rack::Request.new(env)
    # Only redirect if host mismatch and request is not already for canonical host
    if req.host != @canonical_host
      # Build the canonical URL
      target = @app_host + req.fullpath
      headers = { 'Location' => target, 'Content-Type' => 'text/html' }
      return [301, headers, ["Moved permanently to <a href='#{Rack::Utils.escape_html(target)}'>#{Rack::Utils.escape_html(target)}</a>"]]
    end

    @app.call(env)
  end
  end
end

