Given(/the following users exist/) do |users_table|
  users_table.hashes.each do |user|
    User.create!(user)
  end
end

Given "the following posts exist:" do |table|
  table.hashes.each do |posts_attributes|
    user = User.find_by(name: posts_attributes['user'])
    language = Language.find_by(name: posts_attributes['language'])
    
    created_at_time = Time.zone.parse(posts_attributes['created_at'])

    Post.create!(
      user_id: user.id,
      language_id: language.id,
      content: posts_attributes['content'],
      created_at: created_at_time,
      updated_at: created_at_time
    )
  end
end

Then(/I should see all the users/) do
  User.all.each do |user|
    step %(I should see "#{user.name}")
  end
end

Then(/I should see "([^"]*)" before "([^"]*)"/) do |name1, name2|
  name1_index = page.body.index(name1)
  name2_index = page.body.index(name2)
  expect(name1_index).to be < name2_index
end