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

  Scenario: Profile name shown in navbar
    Given I am authenticated as "Anna" with email "anna@example.com" and image "http://example.org/anna.png"
    When I go to the feed page
    And I follow "Sign in"
    Then I should see "Anna"

  Scenario: Missing profile image fallback
    Given I am authenticated as "Ben" with email "ben@example.com" and image ""
    When I go to the feed page
    And I follow "Sign in"
    Then I should see "B"

  Scenario: Sign out clears session
    Given I am authenticated as "Cara" with email "cara@example.com" and image "http://example.org/cara.png"
    When I go to the feed page
    And I follow "Sign in"
    Then I should see "Sign out"
    When I click on my profile
    And I follow "Sign out"
    Then I should see "Sign in"
    And I should not see "cara@example.com"

  Scenario: Multiple users signing in - first user
    Given I am authenticated as "Dana" with email "dana@example.com" and image "http://example.org/dana.png"
    When I go to the feed page
    And I follow "Sign in"
    Then I should see "Dana"

  Scenario: Multiple users signing in - second user replaces session
    Given I am authenticated as "Eli" with email "eli@example.com" and image "http://example.org/eli.png"
    When I go to the feed page
    And I follow "Sign in"
    Then I should see "Eli"

  Scenario: Sign-in persistence across pages
    Given I am authenticated as "Fiona" with email "fiona@example.com" and image "http://example.org/fiona.png"
    When I go to the feed page
    And I follow "Sign in"
    Then I should see "Fiona"
    When I go to the users page
    Then I should still see "Fiona"

