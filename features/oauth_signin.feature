Feature: OAuth sign in and sign out
  As a user
  I want to sign in with Google and see my profile picture in the navbar
  So that I can sign out from the same place

  Scenario: Sign in shows profile image and allows sign out
    Given I am authenticated as "Test User" with email "test.user@example.com" and image "http://example.org/avatar.png"
    When I go to the feed page
    And I follow "Sign in"
    Then I should see an image with src "http://example.org/avatar.png"

    When I click on my profile
    Then I should see "Sign out"

    When I follow "Sign out"
    Then I should see "Sign in"
