source 'https://rubygems.org'

ruby '3.4.1'

# Bundle edge Rails instead: gem 'rails', github: 'rails/rails'
gem 'rails', '8.0'

# Use SCSS for stylesheets
gem 'sass-rails', '~> 5.0'
# Use jquery as the JavaScript library
gem 'jquery-rails'

gem 'puma'

gem 'selenium-webdriver'

gem 'webmock', group: :test # attempting to make translation feature user stories work

gem 'openssl', '~> 3.3', '>= 3.3.2'



# Use Unicorn as the app server
# gem 'unicorn'

gem 'themoviedb'

# Window support
gem 'tzinfo'
gem 'tzinfo-data', platforms: [:mingw, :mswin, :x64_mingw]

# Google Cloud Translation API
gem 'google-cloud-translate', '~> 3.0'

group :development, :test do
  # Call 'byebug' anywhere in the code to stop execution and get a debugger console
    gem 'byebug'

      gem 'rspec-rails'
        gem 'guard-rspec'

          # Use sqlite3 as the database for Active Record
            gem 'sqlite3', '~> 2.1'

            end

            group :development do
              # Access an IRB console on exception pages or by using <%= console %> in views
                # gem 'web-console', '~> 2.0'
                end

                group :production do
                  gem 'pg', '~> 1.1' # for Heroku deployment
                  end

                  group :test do
                    gem 'cucumber-rails', require: false
                    gem 'database_cleaner-active_record'
                    gem 'simplecov', require: false
                    gem "rails-controller-testing"
                  end

                          # Oauth spec
                          gem "omniauth"
                          gem "omniauth-rails_csrf_protection" # protects against CSRF attacks
                          gem "omniauth-google-oauth2"         # or github, facebook, etc.