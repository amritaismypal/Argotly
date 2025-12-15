# Argotly: Building an Everyday Language Network

Amrita Pal (ap4312)

Tony Tian (jt3640)  

Eesha Barua (eb3649)  

Karina Nirmal (kkn2118)

# Functionalities to test:

Note: Argotly only supports English, Spanish, and French.

You are automatically taken to the home page of the app, which will be the feed (containing posts and news articles) page. Pressing "Argotly" in the top left corner reverts you back to this page no matter where you are.

The "Sign in" button is in the top right corner. Clicking on it will redirect you to the google login page; once you log in, the "Sign in" button will be replaced with your google profile icon. 

You can click the language dropdown to filter content by a certain language (filter dropdown is also available on profile page).

Once logged in, you can click on your icon in the top right corner (where you logged in) and select your name to reach the profile page. Once there, choose your default language, which will be used for the target language of the translation feature.

On the profile page, there are your personal posts and personal dictionary. For personal posts, you can add, edit, and delete personal posts. When adding, you must post at least one character and at most 280 characters, as well as assign the language that you are posting in. Editing posts allows you to change text as well as assigned language. For the personal dictionary, you can add, edit, and delete words and their definitions. You can test various functionalities and edge cases (blank words and/or definitions, duplicates, capitalization, character limits).

Going back to the home page, there are posts from other learners as well as news articles with comment functionality. Under the filter dropdown, there are the search bars that allow you to type in whatever words you want to filter by certain posts (or news articles — separate searches for each feed). For posts from other learners, you have two options for translation:

If the post is not in your default language, there is a "Translate to ___" button that, upon clicking, will automatically translate to your default. However, if it is in your default language, then you have a "Translate to" followed by a dropdown where you can select any language that is not your default language. Upon selecting your target language for translation, a "Translate" button will appear which you can click to translate to your chosen language. As an added bonus, if you click on the username of the person who posted, you are taken to their public personal dictionary to see what words they are learning. If you click on your own username on this home page, you also see the public version of your personal dictionary along with a button in the top right corner to take you back to your profile. There are also language chips (with the same functionality as the filter dropdown) to filter the public personal dictionaries by languages. **Note: Our TA confirmed it is okay to have different UIs for the filtering functionality.**

Regarding the news feed, it contains English, Spanish, and French news articles from all over the world. Clicking on the title of the article takes you to a popout seeing the first 300 characters of the article as well as a link to see the full article, allowing learners another way to engage with the language in case there are not too many posts. To incite further engagement and learning, users can comment on articles (and edit and delete their comments) as well as reply to other users.

**Note: Regarding the home page, if not logged in, you can see posts and the news feed, filter by language, search by text, and view users' public personal dictionaries. However, you cannot translate nor comment.**

# Test/Run App Locally:

Ruby version should be 3.4.1

After cloning this repository, run the following commands in order:

```
bundle install
rake db:drop
rake db:create
rake db:migrate
rake db:seed
```

Then run the following to start up the server:

🚀 Startup Script
1. Set up your master.key

Run the following command to create a new master.key.
(You’ll replace its contents in the next step.)

```
EDITOR="code --wait" bin/rails credentials:edit
```

2. Replace the master.key contents

Open config/master.key and replace its contents with the correct key.

🔑 Ask Eesha for the specific key.
⚠️ This key is private — do not commit or publish it to Git under any circumstances.

3. Set the CODESPACE_URL environment variable

If you’re running in a GitHub Codespace, run:

```
export CODESPACE_URL="https://sinister-werewolf-595w79vpvqcpgwx-3000.app.github.dev"
```

If you’re running locally, run:

```
export CODESPACE_URL="http://[::1]:3000"
```

4. Start the Rails server

Run the application on port 3000:
```
bin/rails server -b 0.0.0.0 -p 3000
```

or you can run:
```
rails server
```

5. Verify OmniAuth connection

Once the server is running, confirm that OmniAuth successfully detects and uses the configured `CODESPACE_URL`.

# Run rspec tests

```
bundle exec rspec
```

Current rspec code coverage is a bit over 96%:
[Rspec Code coverage for Hw-bdd-new-feature.pdf](https://github.com/user-attachments/files/24173942/Rspec.Code.coverage.for.Hw-bdd-new-feature.pdf)


# Run user scenarios

```
bundle exec cucumber
```

Right now, there is a chance that you may run into an error that randomly occurs: ```Net::ReadTimeout with #<TCPSocket:(closed)> (Net::ReadTimeout)```.

This is not a consistent error, but it just occurs with browser issues, so just run the specific scenario again and it should pass on the second or third try, depending on browser glitches. For example, if there was a scenario (that starts on line 96) in translate_post.feature that failed with this error message, you would rerun: 

```
bundle exec cucumber features/translate_post.feature:96
```

Here is an example of the user scenario that failed but passed on later runs because timeout did not occur: 
<img width="992" height="201" alt="cucumber error example" src="https://github.com/user-attachments/assets/0414dfbd-5c39-4970-a296-955d18a35dde" />

Current cucumber code coverage is a bit over 86%:
[Cucumber Code coverage for Hw-bdd-new-feature.pdf](https://github.com/user-attachments/files/24173937/Cucumber.Code.coverage.for.Hw-bdd-new-feature.pdf)


# Heroku deployment link: 

Amrita's deployment of main: 
[https://stark-everglades-07413-c836f5dbf3c3.herokuapp.com/](https://stark-everglades-07413-c836f5dbf3c3.herokuapp.com/)
