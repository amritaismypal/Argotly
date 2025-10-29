Feature: Feed
  As a user
  I want to see the posts feed
  So that I can browse items with language chips and translate actions

  Background:
    Given the following movies exist:
      | title                  | rating | release_date |
      | Alpha                  | PG     | 2011-01-01   |
      | Beta                   | PG     | 2015-06-01   |
      | Gamma                  | PG     | 2009-09-01   |

  Scenario: See the feed with language chips
    When I go to the feed page
    Then I should see "Spanish"
    And I should see "Hindi"
    And I should see "Portuguese"
    And I should see "French"

  Scenario: Items are shown newest first
    When I go to the feed page
    Then I should see "Beta" before "Alpha"
    And I should see "Alpha" before "Gamma"

  Scenario: Each card shows translate actions
    When I go to the feed page
    Then I should see "Translate"
