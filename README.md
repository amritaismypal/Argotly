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

```
rails server
```

Click on the localhost link that appears and you will be taken to a static page that represents the feed.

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
