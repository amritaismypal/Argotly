# Argotly: Building an Everyday Language Network

Amrita Pal (ap4312)

Tony Tian (jt3640)  

Eesha Barua (eb3649)  

Karina Nirmal (kkn2118)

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
export CODESPACE_URL="http://localhost:3000"
```

4. Start the Rails server

Run the application on port 3000:
```
bin/rails server -b 0.0.0.0 -p 3000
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

# Heroku deployment link: 

Eesha's deployment of main: 
https://peaceful-gorge-71255-a099d38c9817.herokuapp.com/
