Feature: Users index and show
  As a visitor
  I want to see the list of users and individual user pages
  So that I can browse learners on the site

  Background:
    Given the following users exist:
      | name  | email             | default_language |
      | Alice | alice@example.com | English          |
      | Bob   | bob@example.com   | Spanish          |
    And the following languages exist:
      | name    | code |
      | English | EN   |
      | Spanish | ES   |
    And the following posts exist:
      | user  | language | content           | created_at            |
      | Alice | English  | Hello from Alice | "2025-11-07 09:00:00" |
      | Bob   | Spanish  | Hola from Bob    | "2025-11-08 10:00:00" |

  Scenario: View the users index page
    When I visit the users index
    Then I should see "Alice"
    And I should see "Bob"

  Scenario: View an individual user's page
    When I visit the user page for "Bob"
    Then I should see "Bob"
    And I should not see "Alice" on that page title

  Scenario: Logged-in user sees their profile with all posts
    Given I am logged in as "Alice" with email "alice@example.com"
    When I go to the profile page
    Then I should see "Hello from Alice"
    And I should see "My Posts"
    And I should see "My Dictionary"

  Scenario: Profile filters posts by selected language
    Given I am logged in as "Alice" with email "alice@example.com"
    When I go to "/profile?languages[]=EN"
    Then I should see "Hello from Alice"
    And I should not see "Hola from Bob"

  Scenario: Logged-in user updates default language
    Given I am logged in as "Alice" with email "alice@example.com"
    When I go to the profile page
    And I select "Spanish" from "Default Language"
    And I press "Save"
    Then I should see "Language updated!"
