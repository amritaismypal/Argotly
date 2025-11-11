# This file should contain all the record creation needed to seed the database with its default values.
# The data can then be loaded with the rails db:seed (or created alongside the db with db:setup).
#
# Examples:
#
#   cities = City.create([{ name: 'Chicago' }, { name: 'Copenhagen' }])
#   Mayor.create(name: 'Emanuel', city: cities.first)

# Users
users = [
  { name: 'Alice', email: 'alice@example.com' },
  { name: 'Bob', email: 'bob@example.com' },
  { name: 'Charlie', email: 'charlie@example.com' }
]

users = users.map { |u| User.create!(u) }

# # Friendships
# # Alice and Bob are friends, Bob and Charlie are friends
# friendships = [
#   { user: users[0], friend: users[1] },
#   { user: users[1], friend: users[0] }, # friendships are often bi-directional
#   { user: users[1], friend: users[2] },
#   { user: users[2], friend: users[1] }
# ]

# friendships.each { |f| Friendship.create!(user_id: f[:user].id, friend_id: f[:friend].id) }

# Languages
languages = [
  { name: 'English', code: 'EN' },
  { name: 'Spanish', code: 'ES' },
  { name: 'French', code: 'FR' }
]

languages = languages.map { |l| Language.create!(l) }

# MyPersonalDict
personal_dicts = [
  { user_id: users[0].id, language_id: languages[2].id, word: 'teuf', definition: 'party' },
  { user_id: users[0].id, language_id: languages[2].id, word: 'bouffer', definition: 'to eat' },
  { user_id: users[1].id, language_id: languages[0].id, word: 'slay', definition: 'do something really well' },
  { user_id: users[2].id, language_id: languages[1].id, word: 'chismosa', definition: 'a woman who gossips' }
]
personal_dicts.each { |pd| MyPersonalDict.create!(pd) }

# # UserLanguages
# UserLanguage.create!(user_id: users[0].id, language_id: languages[0].id)
# UserLanguage.create!(user_id: users[0].id, language_id: languages[2].id)
# UserLanguage.create!(user_id: users[1].id, language_id: languages[0].id)
# UserLanguage.create!(user_id: users[2].id, language_id: languages[1].id)

# Posts
posts = [
  { user_id: users[0].id, language_id: languages[0].id, content: 'Hello world!' },
  { user_id: users[1].id, language_id: languages[0].id, content: 'Hi Alice!' },
  { user_id: users[2].id, language_id: languages[1].id, content: 'chismosa' }
]

posts.each { |p| Post.create!(p) }
