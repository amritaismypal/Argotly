Feature: Personal pages (Posts and Dictionary)
  As a user
  I want pages for my own posts and my own dictionary
  So that I can review my content without other users' data

  Background:
    Given the following users exist
      | name  | email             |
      | Alice | alice@example.com |
      | Bob   | bob@example.com   |
    And   the following languages exist:
      | name    | code |
      | English | EN   |
      | Spanish | ES   |

  Scenario: See only my posts on the personal posts page
    And the following posts exist:
      | user  | language | content              | created_at                    |
      | Alice | English  | Hello from Alice 1   | 2025-11-08 10:00:00 -05:00    |
      | Alice | English  | Hello from Alice 2   | 2025-11-09 11:00:00 -05:00    |
      | Bob   | English  | Bob should NOT show  | 2025-11-10 12:00:00 -05:00    |
    When I visit the personal posts page for "Alice"
    Then I should see "Hello from Alice 1"
    And  I should see "Hello from Alice 2"
    And  I should not see "Bob should NOT show"

  Scenario: Personal posts empty state
    When I visit the personal posts page for "Alice"
    Then I should see "No posts yet"

  Scenario: See only my entries on the personal dictionary page
    And the following dictionary entries exist for user "Alice":
      | word  | definition | language |
      | hola  | hello      | Spanish  |
      | adios | goodbye    | Spanish  |
    And the following dictionary entries exist for user "Bob":
      | word  | definition | language |
      | merci | thanks     | Spanish  |
    When I visit the personal dictionary page for "Alice"
    Then I should see "hola"
    And  I should see "adios"
    And  I should not see "merci"

  Scenario: Personal dictionary empty state
    When I visit the personal dictionary page for "Alice"
    Then I should see "No dictionary entries yet"

  Scenario: Navigate from feed → personal posts → personal dictionary → back
    And the following posts exist:
      | user  | language | content          | created_at                    |
      | Alice | English  | Navigation Post  | 2025-11-10 13:00:00 -05:00    |
    When I go to the feed page
    Then I should see "Your Personal Posts"
    When I click "Your Personal Posts"
    Then I should be on the personal posts page for "Alice"
    And  I should see "Navigation Post"
    When I click "Personal Dictionary"
    Then I should be on the personal dictionary page for "Alice"
    When I click "Personal Posts"
    Then I should be on the personal posts page for "Alice"
