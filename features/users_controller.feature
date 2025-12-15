Feature: Users index and show
  As a visitor
  I want to see the list of users and individual user pages
  So that I can browse learners on the site

  Background:
    Given the following users exist:
      | name  | email                | default_language |
      | Alice | alice@example.com    | English          |
      | Bob   | bob@example.com      | Spanish          |

  Scenario: View the users index page
    When I visit the users index
    Then I should see "Alice"
    And I should see "Bob"

  Scenario: View an individual user's page
    When I visit the user page for "Bob"
    Then I should see "Bob"
    And I should not see "Alice" on that page title
