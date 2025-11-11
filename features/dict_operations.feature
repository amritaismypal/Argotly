Feature: My Personal Dictionary

  As a language learner
  So that I can keep track of new words I am learning
  I want to add, edit, or delete a new word and its definition to/in/from my personal dictionary

Background:
  Given I am logged in as "alice@example.com"
  And the following languages exist:
    | name    | code |
    | English | EN   |
    | Spanish | ES   |
    | French  | FR   |
  And   I view my "French" personal dictionary
  Given the following words exist for that user and language:
    | word    | definition |
    | teuf    | party      |
    | bouffer | to eat     |

# view all words
Scenario: see all words in dictionary successfully
  When  I view my "French" personal dictionary
  Then  I should see all of the words

# empty dictionary
Scenario: view an empty dictionary
  Given I am logged in as "alice@example.com"
  When  I view my "Spanish" personal dictionary
  Then  I should see "No words in your dictionary yet"
  
# add new word
Scenario: add a new word and definition successfully
  When  I view my "French" personal dictionary
  When  I fill in "Word" with "c'est ouf"
  And   I fill in "Definition" with "that's crazy"
  And   I press "Add"
  Then  I should see "Word added successfully"
  Then  I should see a row with "c'est ouf" and "that's crazy"

Scenario: cannot add word without definition
  When  I view my "French" personal dictionary
  When  I fill in "Word" with "c'est ouf"
  And   I fill in "Definition" with ""
  When  I press "Add"
  Then  I should see "Definition cannot be blank"

Scenario: cannot add definition without word
  When  I view my "French" personal dictionary
  When  I fill in "Word" with ""
  And   I fill in "Definition" with "that's crazy"
  When  I press "Add"
  Then  I should see "Word cannot be blank"

Scenario: cannot add duplicate word in same language
  When  I view my "French" personal dictionary
  When  I fill in "Word" with "teuf"
  And   I fill in "Definition" with "party"
  When  I press "Add"
  Then  I should see "Word already exists in personal dictionary"

# edit word
Scenario: edit a word and/or its definition
  When  I view my "French" personal dictionary
  When  I follow the "Edit" link in "bouffer"
  And   I fill in "Definition" with "to eat - context involves pigging out"
  And   I press "Update"
  Then  I should see "Word updated successfully"
  Then  I should see a row with "bouffer" and "to eat - context involves pigging out"

# delete word
Scenario: delete a word and its definition
  When  I view my "French" personal dictionary
  When  I follow the "Delete" link in "bouffer"
  Then  I should see "Word deleted successfully"
  Then  I should not see a row with "bouffer" and "to eat"

# edge cases
Scenario: word capitalization does not create duplicates
  When  I view my "French" personal dictionary
  When  I fill in "Word" with "Teuf"
  And   I fill in "Definition" with "party"
  And   I press "Add"
  Then  I should see "Word already exists in personal dictionary"
  And   I should not see a row with "Teuf" and "party"

Scenario: leading/trailing spaces does not create duplicates
  When  I view my "French" personal dictionary
  When  I fill in "Word" with "    teuf    "
  And   I fill in "Definition" with "party"
  And   I press "Add"
  Then  I should see "Word already exists in personal dictionary"
  And   I should not see a row with "    teuf    " and "party"

Scenario: word cannot exceed max character length of 300
  When  I view my "French" personal dictionary
  When  I fill in "Word" with "i am trying to come up with something that is over 300 characters just so that I can create a user scenario for my language learning app's personal dictionary feature. particularly, the word and definitions should not be longer than 300 characters because what sort of informal language actually has that and also for ui purposes"
  And   I fill in "Definition" with "random definition"
  And   I press "Add"
  Then  I should see "Word is too long"
  And   I should not see a row with "i am trying to come up with something that is over 300 characters just so that I can create a user scenario for my language learning app's personal dictionary feature. particularly, the word and definitions should not be longer than 300 characters because what sort of informal language actually has that and also for ui purposes" and "random definition"

Scenario: definition cannot exceed max character length of 300
  When  I view my "French" personal dictionary
  When  I fill in "Word" with "random definition"
  And   I fill in "Definition" with "i am trying to come up with something that is over 300 characters just so that I can create a user scenario for my language learning app's personal dictionary feature. particularly, the word and definitions should not be longer than 300 characters because what sort of informal language actually has that and also for ui purposes"
  And   I press "Add"
  Then  I should see "Definition is too long"
  And   I should not see a row with "random word" and "i am trying to come up with something that is over 300 characters just so that I can create a user scenario for my language learning app's personal dictionary feature. particularly, the word and definitions should not be longer than 300 characters because what sort of informal language actually has that and also for ui purposes"