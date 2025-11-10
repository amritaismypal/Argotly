Rottenpotatoes::Application.configure do
  # Settings specified here will take precedence over those in config/application.rb

  # Code is not reloaded between requests
  config.cache_classes = true

  # Full error reports are disabled and caching is turned on
  config.consider_all_requests_local       = false
  config.action_controller.perform_caching = true

  config.eager_load = true

  # Disable Rails's static asset server (Apache or nginx will already do this)
  # Let Rails serve static files when RAILS_SERVE_STATIC_FILES is set (Heroku sets this env var)
  config.public_file_server.enabled = ENV['RAILS_SERVE_STATIC_FILES'].present?

  # Compress JavaScripts and CSS
  # config.assets.js_compressor = :uglifier

  # Do NOT fallback to the asset pipeline for missing assets in production; precompile assets during build
  config.assets.compile = false

  # Generate digests for assets URLs
  config.assets.digest = true

  # Defaults to Rails.root.join("public/assets")
  # config.assets.manifest = YOUR_PATH

  # Specifies the header that your server uses for sending files
  # config.action_dispatch.x_sendfile_header = "X-Sendfile" # for apache
  # config.action_dispatch.x_sendfile_header = 'X-Accel-Redirect' # for nginx

  # Force all access to the app over SSL, use Strict-Transport-Security, and use secure cookies.
  # config.force_ssl = true

  # See everything in the log (default is :info)
  # config.log_level = :debug

  # Use a different logger for distributed setups
  # config.logger = SyslogLogger.new

  # Use a different cache store in production
  # config.cache_store = :mem_cache_store

  # Enable serving of images, stylesheets, and JavaScripts from an asset server
  # config.action_controller.asset_host = "http://assets.example.com"

  # Precompile additional assets (application.js, application.css, and all non-JS/CSS are already added)
  # config.assets.precompile += %w( search.js )

  # Disable delivery errors, bad email addresses will be ignored
  # config.action_mailer.raise_delivery_errors = false

  # Enable threaded mode
  # config.threadsafe!

  # Enable locale fallbacks for I18n (makes lookups for any locale fall back to
  # the I18n.default_locale when a translation can not be found)
  config.i18n.fallbacks = true

  # Send deprecation notices to registered listeners
  config.active_support.deprecation = :notify

  # active storage
  config.active_storage.service = :database

  # Redirect requests to a canonical host if APP_HOST is set (helps keep cookie domain
  # consistent and prevents OAuth redirect mismatches when router/dyno hostnames vary).
  if ENV['APP_HOST'].present?
    # autoload path ensures middleware class is available
    config.eager_load_paths << Rails.root.join('lib') unless config.eager_load_paths.include?(Rails.root.join('lib'))
    require Rails.root.join('lib', 'middleware', 'canonical_host').to_s
    # middleware is namespaced under Middleware::CanonicalHost
    config.middleware.insert_before(0, Middleware::CanonicalHost)
  end

  # Log to STDOUT if requested (Heroku recommends logging to stdout)
  if ENV['RAILS_LOG_TO_STDOUT'].present?
    logger           = ActiveSupport::Logger.new($stdout)
    logger.formatter = config.log_formatter
    config.logger    = ActiveSupport::TaggedLogging.new(logger)
  end

end
