Feature: News Article Comments
  As a user
  I want to comment and reply on news articles
  So that I can engage with the community on current topics

  Background:
    Given the following users exist:
      | name    | email               | default_language |
      | Alice   | alice@example.com   | English          |
      | Bob     | bob@example.com     | English          |
      | Charlie | charlie@example.com | Spanish          |
    And the following languages exist:
      | name    | code |
      | English | EN   |
      | Spanish | ES   |
      | French  | FR   |
    And the following news articles exist:
      | title                   | language | url                                 |
      | Breaking News Story     | EN       | https://news.example.com/story1     |
      | Tech Innovation Update  | EN       | https://news.example.com/story2     |
      | International Headlines | ES       | https://news.example.com/story3     |

  Scenario: Cannot post comment without being logged in
    When I go to the feed page
    Then I should see "Sign in to comment" on news articles
    
  # News Comments Scenarios
  @javascript
  Scenario: Add a comment to a news article
    Given I am logged in as "Alice" with email "alice@example.com"
    When I go to the feed page
    And  I add a comment "Great article!" to the first news article
    Then I should see the comment "Great article!" on the news article

  @javascript
  Scenario: Reply to a news comment
    Given I am logged in as "Alice" with email "alice@example.com"
    When I go to the feed page
    And  I add a comment "Interesting news" to the first news article
    And  I reply "I agree completely" to the "Interesting news" comment
    Then I should see the reply "I agree completely" nested under the original comment

  @javascript
  Scenario: Edit my own news comment
    Given I am logged in as "Alice" with email "alice@example.com"
    When I go to the feed page
    And  I add a comment "Original comment" to the first news article
    And  I edit my news comment to say "Updated comment"
    Then I should see the updated comment "Updated comment"

  @javascript
  Scenario: Delete my own news comment
    Given I am logged in as "Alice" with email "alice@example.com"
    When I go to the feed page
    And  I add a comment "Comment to delete" to the first news article
    And  I delete my news comment
    Then the comment should be replaced with "[This comment has been deleted]"
    And  I should not see comment actions

  @javascript
  Scenario: Cancel editing a comment
    Given I am logged in as "Alice" with email "alice@example.com"
    When I go to the feed page
    And  I add a comment "My comment" to the first news article
    And I click "Edit" on the comment
    And I type "Changed text" into the edit box
    And  I click "Cancel" on the edit form
    Then the edit form should be hidden
    And  the original comment should still be visible

  @javascript
  Scenario: Cannot edit another user's comment
    Given I am logged in as "Bob" with email "bob@example.com"
    And   the first news article has a comment "Bob's comment" by "Bob"
    When I go to the feed page
    And  I am logged in as "Alice" with email "alice@example.com"
    And  I go to the feed page
    And  I try to edit another user's comment
    Then I should not see an edit option

  @javascript
  Scenario: Cannot delete another user's comment
    Given I am logged in as "Bob" with email "bob@example.com"
    And   the first news article has a comment "Bob's comment" by "Bob"
    When I go to the feed page
    And  I am logged in as "Alice" with email "alice@example.com"
    And  I go to the feed page
    And  I try to delete another user's comment
    Then I should not see a delete option

  # Multiple nested replies
  @javascript
  Scenario: Multiple levels of comment nesting
    Given I am logged in as "Alice" with email "alice@example.com"
    When I go to the feed page
    And  I add a comment "Level 1 comment" to the first news article
    And  I reply "Level 2 reply" to the "Level 1 comment" comment
    Then I should see the reply "Level 2 reply" nested under the original comment
    And  I should see the comment "Level 1 comment" on the news article

  @javascript
  Scenario: Unauthorized user cannot edit another user's comment via form submission
    Given I am logged in as "Bob" with email "bob@example.com"
    And  Bob has commented "Great insights!" on the news article "Breaking News Story"
    When I am logged in as "Alice" with email "alice@example.com"
    And  I go to the feed page
    Then I should see reply button for the "Great insights!" comment
    And  I should not see edit button for the "Great insights!" comment

  @javascript
  Scenario: Unauthorized user cannot delete another user's comment via form submission
   Given I am logged in as "Bob" with email "bob@example.com"
    And  Bob has commented "Great insights!" on the news article "Breaking News Story"
    When I am logged in as "Alice" with email "alice@example.com"
    And  I go to the feed page
    Then I should see reply button for the "Great insights!" comment
    And  I should not see delete button for the "Great insights!" comment
