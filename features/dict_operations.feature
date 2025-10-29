Feature: My Personal Dictionary

  As a language learner
  So that I can keep track of new words I am learning
  I want to add, edit, or delete a new word and its definition to/in/from my personal dictionary

Background: words in dictionary database

  Given I am logged in as "alice@example.com"
  And I am viewing my "French" personal dictionary
  And the following words exist for that user and language:
  | word        | definition     |
  | teuf        | party          |
  | bouffer     | to eat         |

Scenario: add one new word
  Given I am logged in
  And   I am on the personal dictionary page
  And   I view my "French" list
  When  I press "+"
  And   I fill in "Word" with "c'est ouf"
  And   I fill in "Definition" with "that's crazy"
  When  I press "Add"
  Then  I should see a row with "c'est ouf" and "that's crazy"

Scenario: cannot add word without definition
  Given I am logged in
  And   I am on the personal dictionary page
  And   I view my "French" list
  When  I press "+"
  And   I fill in "Word" with "c'est ouf"
  When  I press "Add"
  Then  I should see an error message "Add definition for word"

Scenario: cannot add duplicate word in same language
  Given I am logged in
  And   I am on the personal dictionary page
  And   I view my "French" list
  When  I press "+"
  And   I fill in "Word" with "teuf"
  And   I fill in "Definition" with "party"
  When  I press "Add"
  Then  I should see an error message "Word already exists in personal dictionary"

Scenario: edit a word and/or its definition
  Given I am logged in
  And   I am on the personal dictionary page
  And   I view my "French" list
  When  I edit the entry "bouffer"
  And   I fill in "Word" with "bouffer" # does not have to be updated
  And   I fill in "Definition" with "to eat - context involves pigging out" # updated
  And   I press "Update"
  Then  I should see a row with "bouffer" and "to eat - context involves pigging out"

Scenario: delete a word and its definition
  Given I am logged in
  And   I am on the personal dictionary page
  And   I view my "French" list
  Given I see a row with "bouffer" and "to eat"
  When  I press the trash icon next to "to eat"
  Then  I should see no longer a row with "bouffer" and "to eat"