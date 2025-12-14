Feature: Available Languages
  As a client application
  I want to retrieve a list of supported languages
  So that I can present a language selection option to the user

  Scenario: Retrieve available languages ordered by name
    Given the following languages exist in the database:
      | name    | code |
      | Spanish | es   |
      | English | en   |
      | French  | fr   |
    When I send a GET request to "/languages/available"
    Then I should receive a JSON response with the languages ordered:
      | name    | code |
      | English | en   |
      | French  | fr   |
      | Spanish | es   |

  Scenario: Retrieve empty list when no languages exist
    Given no languages exist in the database
    When I send a GET request to "/languages/available"
    Then I should receive a JSON response with 0 languages