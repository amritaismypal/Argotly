Given(/the following users exist/) do |users_table|
  users_table.hashes.each do |user|
    User.create!(user)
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