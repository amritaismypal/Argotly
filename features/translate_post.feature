Feature: Translate a post
  As a user
  I want to translate a post to English
  So that I can understand posts in other languages

  Background:
    Given the following users exist:
      | name    | email                  | default_language   |
      | Alice   | alice@example.com      | English            |
      | Bob     | bob@example.com        | Spanish            |
      | Charlie | charlie@example.com    | English            |
    And   the following languages exist:
      | name    | code |
      | English | EN   |
      | Spanish | ES   |
      | French  | FR   |
    And   the following posts exist:
      | user    | language | content            | created_at            |
      | Alice   | French   | bouffer            | "2025-11-08 09:00:00" |
      | Bob     | Spanish  | chismosa           | "2025-11-09 10:00:00" |
      | Charlie | Spanish  | sdifuisu           | "2025-11-10 10:00:00" |
      | Alice   | English  | Hello from Alice   | "2025-11-07 09:00:00" |
  
  Scenario: Cannot translate without being logged in
    When I go to the feed page
    Then I should see "Sign in to translate" for any post

  @javascript
  Scenario: Translate a post to default language
    Given I am logged in as "Alice" with email "alice@example.com"
    When I go to the feed page
    And  I click the "Translate to English" button for the post "chismosa"
    Then I should see "Translating..." for that post
    Then I should see the translation "gossip" for that post

  @javascript
  Scenario: Translating one post does not translate a different post
    Given I am logged in as "Alice" with email "alice@example.com"
    When I go to the feed page
    And  I click the "Translate to English" button for the post "chismosa"
    Then I should see "Translating..." for that post
    Then I should see the translation "gossip" for that post
    And  I should still see "bouffer" on another post

  @javascript
  Scenario: Error message displayed when translation fails
    Given I am logged in as "Alice" with email "alice@example.com"
    And  translation service is down
    When I go to the feed page
    And  I click the "Translate to English" button for the post "chismosa"
    Then I should see "Error occurred during translation" for that post

  @javascript
  Scenario: Translate to a specific target language
    Given I am logged in as "Alice" with email "alice@example.com"
    When I go to the feed page
    And  I translate the post "Hello from Alice" to "Spanish"
    Then I should see "Translating..." for that post
    Then I should see the translation for "Hello from Alice" in "Spanish"

  @javascript
  Scenario: Translate dropdown appears only for posts in default language
    Given I am logged in as "Alice" with email "alice@example.com"
    When I go to the feed page
    Then I should see a "Translate To:" dropdown for the post "Hello from Alice"
    And  I should not see a "Translate To:" dropdown for the post "chismosa"

  @javascript
  Scenario: HTML entities are properly decoded in translations
    Given I am logged in as "Alice" with email "alice@example.com"
    And  posts with HTML content exist
    When I go to the feed page
    And  I click the "Translate to English" button for the first post
    Then the translation should properly decode HTML entities

  @javascript
  Scenario: Error displayed when post is not found
    Given I am logged in as "Alice" with email "alice@example.com"
    When I attempt to translate a non-existent post with id "99999"
    Then I should see an error message "Post not found"

  @javascript
  Scenario: Error displayed when post is not found for translating to default language
    Given I am logged in as "Alice" with email "alice@example.com"
    When I attempt to translate a non-existent post to target with id "99999" and target "Spanish"
    Then I should see an error message "Post not found"

 @javascript
  Scenario: Post in default language returns available languages
    Given I am logged in as "Alice" with email "alice@example.com"
    When I go to the feed page
    And  I attempt to translate the post "Hello from Alice" which is in my default language
    Then the API response should indicate the post is in default language with available languages

  @javascript
  Scenario: Error displayed for invalid target language
    Given I am logged in as "Alice" with email "alice@example.com"
    When I go to the feed page
    And  I attempt to translate post "Hello from Alice" to invalid language "Klingon"
    Then I should see an error message in the translation result

  @javascript
  Scenario: Translation service error for translating to default language
    Given I am logged in as "Alice" with email "alice@example.com"
    And  translation service is down
    When I go to the feed page
    And  I translate the post "Hello from Alice" to "Spanish"
    Then I should see "Error occurred during translation" for that post
