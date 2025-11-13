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
    And   the following languages exist:
      | name    | code |
      | English | EN   |
      | Spanish | ES   |
      | French  | FR   |
    And   the following posts exist:
      | user    | language | content              | created_at            |
      | Alice   | English  | Hello from Alice   | "2025-11-08 09:00:00" |
      | Bob     | English  | Bob's first post   | "2025-11-09 10:00:00" |
      | Charlie | Spanish  | chismosa           | "2025-11-10 11:00:00" |

  Scenario: See the feed with language chips
    When I go to the feed page
    Then I should see "Spanish"
    And  I should see "English"
    And  I should see "French"

  @javascript
  Scenario: Selecting a language chip
    When I go to the feed page
    And  I click the "Spanish" chip
    Then the "Spanish" chip should be active
    And  the "French" chip should not be active

  @javascript
  Scenario: Changing the selected language chip
    When I go to the feed page
    And  I click the "French" chip
    Then the "French" chip should be active

    When I click the "Spanish" chip
    Then the "Spanish" chip should be active
    And  the "French" chip should not be active

  Scenario: See the author, content, and date of each post
    When I go to the feed page
    Then I should see "Charlie"
    Then I should see "chismosa"
    Then I should see "November 10, 2025"
    Then I should see "Bob"
    Then I should see "Bob's first post"
    Then I should see "November 09, 2025"
    Then I should see "Alice"
    Then I should see "Hello from Alice"
    Then I should see "November 08, 2025"

  Scenario: Items are shown newest first
    When I go to the feed page
    Then I should see "Charlie" before "Bob"
    And  I should see "Bob" before "Alice"

  Scenario: Each card shows translate actions
    When I go to the feed page
    Then I should see "Translate"

  Scenario: Post filtering
    When I go to the feed page
    And  I click on "Spanish"
    Then I should see "chismosa"

    When I click on "English"
    Then I should see "Hello from Alice"
    Then I should see "Bob's first post"
    
    When I fill in "Search posts" with "hel"
    And I press "Search"
    Then I should see "Hello from Alice"


    