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

  Scenario: See the feed with language filter dropdown
    When I go to the feed page
    Then I should see "Filter by Languages"
    And I should see "English"
    And I should see "Spanish"
    And I should see "French"

  @javascript
  Scenario: Filter posts by language
    When I go to the feed page
    And I open the language dropdown

    # Filter Spanish
    And I check the language "Spanish"
    And I should see "chismosa"
    And I should not see "Hello from Alice"
    And I should not see "Bob's first post"

    # Search
    When I go to the feed page
    And I search feed posts for "hel"
    And I press the posts search button
    Then I should see "Hello from Alice"
    And I should not see "Bob's first post"
    And I should not see "chismosa"