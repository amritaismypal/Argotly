Feature: User Feed
  As a user
  I want to see the posts feed
  So that I can browse items with language chips and translate actions

  Background:
    Given the following users exist
      | name    | email               |
      | Alice   | alice@example.com   |
      | Bob     | bob@example.com     |
      | Charlie | charlie@example.com |

  Scenario: See the feed with language chips
    When I go to the feed page
    Then I should see "Spanish"
    And I should see "Hindi"
    And I should see "Portuguese"
    And I should see "French"

  Scenario: Items are shown newest first
    When I go to the feed page
    Then I should see "Charlie" before "Bob"
    And I should see "Bob" before "Alice"

  Scenario: Each card shows translate actions
    When I go to the feed page
    Then I should see "Translate"
