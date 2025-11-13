Feature: Translate a post
  As a user
  I want to translate a post to English
  So that I can understand posts in other languages

  Background:
    Given the following users exist:
      | name    | email                  |
      | Alice   | alice@example.com      |
      | Bob     | bob@example.com        |
      | Charlie | charlie@example.com    |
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

  @javascript
  Scenario: Translate a post to English
    When I go to the feed page
    And  I click the "Translate" button for the post "chismosa"
    Then I should see "Translating..." for that post
    Then I should see the translation "gossip" for that post

  # @javascript
  # Scenario: Translating one post does not translate a different post
  #   When I go to the feed page
  #   And  I click the "Translate" button for the post "chismosa"
  #   Then I should see "Translating..." for that post
  #   Then I should see the translation "gossip" for that post
  #   And  I should still see "bouffer" on another post

  # @javascript
  # Scenario: Translating a post fails
  #   When I go to the feed page
  #   And  I click the "Translate" button for the post "sdifuisu"
  #   Then I should see "Translating..." for that post
  #   And  I should see "Error occurred during translation" for that post
