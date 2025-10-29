Feature: view feed

  Given the following users exist
    | name    | email               |
    | Alice   | alice@example.com   |
    | Bob     | bob@example.com     |
    | Charlie | charlie@example.com |

  Then I should see "Alice" before "Bob"
  Then I should see all the users
