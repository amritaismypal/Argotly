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
