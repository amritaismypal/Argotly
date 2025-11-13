require_dependency Rails.root.join('app/services/google_translate_service.rb')
require 'rspec/mocks/standalone'
require 'webmock/cucumber'

Before('@javascript') do
  # Allow Capybara's server
  WebMock.disable_net_connect!(allow_localhost: true, allow: '[::1]')
end

# Make RSpec's 'allow', 'receive', etc. methods available in steps
World(RSpec::Mocks::ExampleMethods)

# Set up and tear down RSpec Mocks for each scenario
# This is crucial to prevent stubs from leaking between tests
Before do
  RSpec::Mocks.setup
end

After do
  begin
    RSpec::Mocks.verify
  ensure
    RSpec::Mocks.teardown
  end
end