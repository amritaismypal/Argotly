Given(/^I am authenticated as "([^"]*)" with email "([^"]*)" and image "([^"]*)"$/) do |name, email, image|
  OmniAuth.config.test_mode = true
  OmniAuth.config.mock_auth[:google_oauth2] = OmniAuth::AuthHash.new({
    provider: 'google_oauth2',
    uid: '123456789',
    info: {
      name: name,
      email: email,
      image: image
    }
  })
end

Then(/^I should see an image with src "([^"]*)"$/) do |src|
  expect(page).to have_css("img[src='#{src}']")
end

When(/^I click on my profile$/) do
  click_profile
end

After do
  # reset OmniAuth test mode after each scenario
  OmniAuth.config.test_mode = false
  OmniAuth.config.mock_auth[:google_oauth2] = nil
end


def click_profile
  # Ordered list of selectors to try. The first one found will be clicked.
  selectors = [
    'a#profileDropdown',
    '.nav-link.dropdown-toggle',
    'nav img',
    '.navbar-nav img',
    '.nav-item .rounded-circle'
  ]

  selector = selectors.find { |s| page.has_css?(s) }
  unless selector
    raise Capybara::ElementNotFound, 'Could not find profile element to click'
  end

  find(selector, match: :first).click
end
