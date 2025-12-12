Feature: User Feed News
  As a user
  I want to see the news articles feed
  So that I can browse through updated articles and comment and reply to people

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
    And   the following news articles exist:
      | title                   | language | url                                 | description                    | source           | published_at        |
      | Breaking News Story     | EN       | https://news.example.com/story1     | Latest breaking news           | Test News Source | 2025-12-10 10:00:00 |
      | Tech Innovation Update  | EN       | https://news.example.com/story2     | New tech developments          | Tech Daily       | 2025-12-09 10:00:00 |
      | International Headlines | ES       | https://news.example.com/story3     | Noticias internacionales       | El Mundo         | 2025-12-08 10:00:00 |
      | French Culture News     | FR       | https://news.example.com/story4     | Nouvelles culturelles          | Le Monde         | 2025-12-07 10:00:00 |

  # Basic Feed Display
  Scenario: View news articles in the feed
    When I go to the feed page
    Then I should see news articles displayed in the feed

  # Article Display Properties
  Scenario: News articles display source information
    When I go to the feed page
    Then news articles should display source information
    And  news articles should display publication date

  Scenario: News article links are clickable
    When I go to the feed page
    Then news article links should be valid URLs

  Scenario: News articles are ordered by publication date
    When I go to the feed page
    Then news articles should be sorted by publication date in descending order

  # Search Functionality
  Scenario: Search filters news headlines
    When I go to the feed page
    And  I search news for "breaking"
    Then I should see only news articles matching "breaking"

  Scenario: Search with partial match
    When I go to the feed page
    And  I search news for "tech"
    Then I should see only news articles matching "tech"

  Scenario: Empty search returns all articles
    When I go to the feed page
    And  I search news for ""
    Then I should see all available news articles

  Scenario: Search with no results
    When I go to the feed page
    And  I search news for "nonexistent"
    Then I should see no news articles

  # Combined Feed Display
  Scenario: Feed displays both user posts and news articles
    When I go to the feed page
    Then I should see user-created posts
    And  I should see news articles from external sources
    And  both should be displayed in reverse chronological order

  Scenario: Search posts works independently
    When I go to the feed page
    And  I search posts for "tech"
    Then I should see matching posts or news articles

  # JavaScript-Dependent Scenarios
  @javascript
  Scenario: News refresh happens on page load
    When I go to the feed page
    Then news articles should be fetched from news APIs
    And  news articles should be persisted to database

  @javascript
  Scenario: News article modal displays full content
    When I go to the feed page
    And  I click on a news article headline
    Then a modal should appear with the full article content
    And  the modal should have a link to the original article

  @javascript
  Scenario: News article links open in new tab
    When I go to the feed page
    Then news article "Read full article" links should have target="_blank"

  @javascript
  Scenario: Language filter persists across search
    When I go to the feed page
    And  I select "Spanish" language filter
    And  I search news for "internacional"
    Then the Spanish language filter should still be active
    And  I should only see Spanish news articles matching "internacional"

  # Article without description
  Scenario: Display article without description
    Given the following news articles exist:
      | title              | language | url                             | source       | published_at        |
      | No Description     | EN       | https://news.example.com/test   | Test Source  | 2025-12-11 10:00:00 |
    When I go to the feed page
    Then I should see "No Description"

  # Multiple language filters
  @javascript
  Scenario: Switch between different language filters
    When I go to the feed page
    And  I select "English" language filter
    Then I should only see English news content
    When I select "Spanish" language filter
    Then I should only see Spanish news content
    When I select "French" language filter
    Then I should only see French news content