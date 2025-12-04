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
