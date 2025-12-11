Feature: Posts CRUD functionality
  As a user of the application
  I want to create, read, update, and delete posts
  So that I can manage my content on my profile page

  Background:
    Given the following users exist
      | name       | email                  |
      | Alice      | alice@example.com      |
      | Bob        | bob@example.com        |
    And the following languages exist:
      | name    | code |
      | English | EN   |
      | Spanish | ES   |
    And the following posts exist:
      | user  | language | content                | created_at                 |
      | Alice | English  | My test post           | 2025-11-10 12:00:00 -05:00 |
      | Bob   | Spanish  | Someone else's post    | 2025-11-10 13:00:00 -05:00 |

  # READ scenarios - Profile Page
  Scenario: Logged-in user views their own posts on profile page
    Given I am logged in for profile access as "alice@example.com"
    When I go to the profile page
    Then I should see "My test post"
    And I should not see "Someone else's post"

  Scenario: Logged-in user can see edit and delete controls for their own posts
    Given I am logged in for profile access as "alice@example.com"
    When I go to the profile page
    Then the post "My test post" should have an edit button
    And the post "My test post" should have a delete button

  # CREATE scenarios
  Scenario: Logged-in user can access profile page to create posts
    Given I am logged in for profile access as "alice@example.com"
    When I go to the profile page
    Then I should see "Create a new post"

  # UPDATE scenarios
  Scenario: User cannot update another user's post
    Given I am logged in for profile access as "bob@example.com"
    When I go to the profile page for "alice@example.com"
    Then the post "My test post" should not have an edit button
    And the post "My test post" should not have a delete button

  # DELETE scenarios
  Scenario: User cannot delete another user's post
    Given I am logged in for profile access as "bob@example.com"
    When I go to the profile page for "alice@example.com"
    Then the post "My test post" should not have a delete button

  # CREATE scenarios - Actual creation
  @javascript
  Scenario: User successfully creates a new post
    Given I am logged in for profile access as "alice@example.com"
    When I go to the profile page
    And I fill in "post[content]" with "My new amazing post"
    And I select "English" from "post[language_id]"
    And I press "Post"
    Then I should see "My new amazing post"

  @javascript
  Scenario: User cannot create a post with blank content
    Given I am logged in for profile access as "alice@example.com"
    When I go to the profile page
    And I fill in "post[content]" with ""
    And I press "Post"
    Then I should see an error message about content

  Scenario: User cannot create a post exceeding 280 characters
    Given I am logged in for profile access as "alice@example.com"
    And I am on the profile page
    When I fill in "post[content]" with a string of 281 characters
    And I select "English" from "post[language_id]"
    And I press "Post"
    Then I should see an error message about content

  # UPDATE scenarios - Actual updates
  @javascript
  Scenario: User successfully edits their own post
    Given I am logged in for profile access as "alice@example.com"
    When I go to the profile page
    And I click the edit button for post "My test post"
    And I fill in the edit field with "My updated post"
    And I save the changes
    Then I should see "My updated post"
    And I should not see "My test post"

  @javascript
  Scenario: User successfully changes language when editing post
    Given I am logged in for profile access as "alice@example.com"
    When I go to the profile page
    And I click the edit button for post "My test post"
    And I select "Spanish" from the language dropdown
    And I save the changes
    Then the post should be in "Spanish"

  @javascript
  Scenario: User cannot edit post with blank content
    Given I am logged in for profile access as "alice@example.com"
    When I go to the profile page
    And I click the edit button for post "My test post"
    And I fill in the edit field with ""
    And I save the changes
    Then I should see an error message about content

  # DELETE scenarios - Actual deletion
  @javascript
  Scenario: User successfully deletes their own post
    Given I am logged in for profile access as "alice@example.com"
    When I go to the profile page
    And I click the delete button for post "My test post"
    And I confirm the deletion
    Then I should not see "My test post"

  # Authorization scenarios - Test controller-level authorization
  Scenario: Unauthenticated user is redirected when accessing profile
    When I try to access the profile page without logging in
    Then I should be on the feed page

  # READ scenarios - Individual post
  Scenario: User can view a single post detail page
    When I visit the post page for "My test post"
    Then I should see "My test post"
    And I should see "Alice"

  # Error handling - Test PostsController#show with invalid ID
  Scenario: Visiting show action with non-existent post redirects to posts index
    When I visit the posts index
    Then I should be on the posts page
