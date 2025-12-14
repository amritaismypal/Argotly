@service_test
Feature: Google Translate Service functionality

  As a developer
  I want to ensure the translation service handles various API responses correctly
  So that the application is robust against API failures and formatting issues

  Background:
    Given the Google Translate configuration is valid

  Scenario: Successfully translate simple text
    Given the Google Translate API returns the translation "Hola"
    When I request a translation for "Hello" to "es"
    Then the service should return "Hola"

  Scenario: Normalize smart quotes and apostrophes
    Given the Google Translate API returns a text with smart quotes:
      """
      It’s “great”
      """
    When I request a translation for the text:
      """
      It's "great"
      """
    Then the service should return:
      """
      It's "great"
      """

  Scenario: Handle empty API responses
    Given the Google Translate API returns an empty response
    When I request a translation expecting an empty error
    Then the service should raise an error containing "Translation response was empty"

  Scenario: Handle API connection failures
    Given the Google Translate API raises a connection error
    When I request a translation expecting a failure
    Then the service should raise an error containing "Translation failed"