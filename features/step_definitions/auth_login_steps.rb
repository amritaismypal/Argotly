Given(/^I am logged in as "([^"]*)" with email "([^"]*)"$/) do |name, email|
  OmniAuth.config.test_mode = true

  OmniAuth.config.mock_auth[:google_oauth2] = OmniAuth::AuthHash.new(
    provider: 'google_oauth2',
    uid: '123456789',
    info: {
      name: name,
      email: email,
      image: 'https://example.com/default.png'
    }
  )

  visit '/'
  
  visit '/auth/google_oauth2/callback'
  
  expect(page).to have_content(name, wait: 10)
end

When(/^I log out$/) do
  click_button 'Sign Out'
end