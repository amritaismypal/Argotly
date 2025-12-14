require 'google/cloud/translate'

# IMPORTANT: This hook runs only for scenarios tagged with @service_test.
# It removes the global stub from rspec_mocks.rb so we can test the REAL
# internal logic of the class.
Before('@service_test') do
  # 1. Reset the Service class to its original state (removing the global stub)
  RSpec::Mocks.space.proxy_for(GoogleTranslateService).reset
  
  # 2. Reset the Google Cloud library mock to ensure a clean slate
  RSpec::Mocks.space.proxy_for(Google::Cloud::Translate).reset
end

Given("the Google Translate configuration is valid") do
  # Mock Rails credentials to avoid errors during client initialization
  allow(Rails.application.credentials).to receive(:dig)
    .with(:google, :translation_key_json)
    .and_return('{"type": "service_account"}')

  allow(Rails.application.credentials).to receive(:dig)
    .with(:google, :translation_project_id)
    .and_return('test-project-id')
end

Given("the Google Translate API returns the translation {string}") do |translated_text|
  setup_google_translate_mock(translated_text)
end

Given("the Google Translate API returns a text with smart quotes:") do |text_block|
  # We construct specific unicode to match the Regex in the service
  complex_string = "It\u2019s \u201Cgreat\u201D"
  setup_google_translate_mock(complex_string)
end

Given("the Google Translate API returns an empty response") do
  mock_service = double("Google::Cloud::Translate::Service")
  mock_response = double("Response")

  allow(Google::Cloud::Translate).to receive(:translation_service)
    .and_yield(double("Config").as_null_object)
    .and_return(mock_service)
  
  # Return empty array to trigger the "Translation response was empty" line
  allow(mock_response).to receive(:translations).and_return([]) 
  allow(mock_service).to receive(:translate_text).with(any_args).and_return(mock_response)
end

Given("the Google Translate API raises a connection error") do
  allow(Google::Cloud::Translate).to receive(:translation_service)
    .and_raise(StandardError.new("API Connection Timeout"))
end

When("I request a translation for {string} to {string}") do |text, lang|
  @result = GoogleTranslateService.translate(text, lang)
end

When("I request a translation for the text:") do |text_block|
  @result = GoogleTranslateService.translate(text_block.strip, 'en')
end

When("I request a translation expecting an empty error") do
  begin
    GoogleTranslateService.translate("test", "en")
  rescue => e
    @error = e
  end
end

When("I request a translation expecting a failure") do
  begin
    GoogleTranslateService.translate("test", "en")
  rescue => e
    @error = e
  end
end

Then("the service should return {string}") do |expected_text|
  expect(@result).to eq(expected_text)
end

Then("the service should return:") do |expected_text_block|
  expect(@result).to eq(expected_text_block.strip)
end

Then("the service should raise an error containing {string}") do |error_fragment|
  expect(@error).not_to be_nil
  expect(@error.message).to include(error_fragment)
end

def setup_google_translate_mock(returned_text)
  mock_service = double("Google::Cloud::Translate::Service")
  mock_response = double("Response")
  mock_translation = double("Translation")

  allow(Google::Cloud::Translate).to receive(:translation_service)
    .and_yield(double("Config").as_null_object)
    .and_return(mock_service)
  
  allow(mock_translation).to receive(:translated_text).and_return(returned_text)
  allow(mock_response).to receive(:translations).and_return([mock_translation])
  
  # We use `any_args` to ensure this mock works regardless of input
  allow(mock_service).to receive(:translate_text).with(any_args).and_return(mock_response)
end