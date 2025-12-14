Given("the following languages exist in the database:") do |table|
  # Iterate through the cucumber table and create records
  table.hashes.each do |row|
    Language.find_or_create_by!(name: row['name'], code: row['code'])
  end
end

Given("no languages exist in the database") do
  Language.delete_all
end

When("I send a GET request to {string}") do |path|
  # Capybara's 'visit' works for GET requests even if they return JSON
  visit path
end

Then("I should receive a JSON response with the languages ordered:") do |expected_table|
  # 1. Parse the JSON response from the page body
  json_response = JSON.parse(page.body)
  
  # 2. Extract the 'languages' array
  actual_languages = json_response['languages']
  
  # 3. Convert keys to strings to match Cucumber's table format 
  formatted_actual = actual_languages.map do |lang|
    {
      'name' => lang['name'],
      'code' => lang['code']
    }
  end

  # 4. Compare the arrays. 
  expect(formatted_actual).to eq(expected_table.hashes)
end

Then("I should receive a JSON response with {int} languages") do |count|
  json_response = JSON.parse(page.body)
  expect(json_response['languages'].count).to eq(count)
end