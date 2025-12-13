# Argotly: Building an Everyday Language Network

Amrita Pal (ap4312)

Tony Tian (jt3640)  

Eesha Barua (eb3649)  

Karina Nirmal (kkn2118)

# Functionalities to test:

You will be taken to a static page that represents the feed. Pressing "Argotly" in the top left corner reverts you back to this page no matter where you are.

The login details are explained later down in the ReadMe.

You can click one of the 3 language chips to filter posts by a certain language.

Selecting "Translate" will translate the post into English (default language for now) and will keep other posts in their original language.

The search bar allows you to type in whatever words you want to filter by certain posts.

Selecting the "Personal Posts" button in the top right corner takes you to a preset user's personal posts that they have made. Once on that page, there is a button called "Personal Dictionary" that takes you to that user's personal dictionary.

Right now, the personal dictionary static page above does not contain all of its functionality, but you can test it like this: in the URL, append "users/1/languages/3" to see the personal dictionary page and test various functionalities and edge cases (blank words and/or definitions, duplicates, capitalization). Note: other than French (id=3), other available languages are Spanish (id=2) and English (id=1). There are 3 preloaded users (user_ids 1,2,3).

# Test/Run App Locally:

Ruby version should be 3.4.1

After cloning this repository, run the following commands in order:

```
bundle install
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

In the URL, append "users/1/languages/3" to see the personal dictionary page and test various functionalities and edge cases (blank words and/or definitions, duplicates, capitalization). Note: other than French (id=3), other available languages are Spanish (id=2) and English (id=1). There are 3 preloaded users (user_ids 1,2,3). 

# Run rspec tests

```
bundle exec rspec
```

# Run user scenarios

```
bundle exec cucumber
```

Right now, there is a chance that you may run into an error that randomly occurs: ```Net::ReadTimeout with #<TCPSocket:(closed)> (Net::ReadTimeout)```.

This is not a consistent error, but it just occurs with browser issues, so just run the specific scenario again and it should pass on the second or third try, depending on browser glitches. For example, if there was a scenario (that starts on line 96) in translate_post.feature that failed with this error message, you would rerun: 

```
bundle exec cucumber features/translate_post.feature:96
```

# Heroku deployment link: 

Amrita's deployment of main: 
[https://peaceful-gorge-71255-a099d38c9817.herokuapp.com/](https://stark-everglades-07413-c836f5dbf3c3.herokuapp.com/)
