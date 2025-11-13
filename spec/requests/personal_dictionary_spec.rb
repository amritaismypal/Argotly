require "rails_helper"

RSpec.describe "Personal Dictionary", type: :request do
  let!(:spanish) { Language.create!(name: "Spanish", code: "ES") }
  let!(:french)  { Language.create!(name: "French",  code: "FR") }

  let!(:user)    { User.create!(name: "Alice", email: "alice@example.com") }
  let!(:other)   { User.create!(name: "Bob",   email: "bob@example.com") }

  let!(:entry_1) do
    MyPersonalDict.create!(
      user: user,
      language: spanish,
      word: "hola",
      definition: "hello"
    )
  end

  let!(:entry_2) do
    MyPersonalDict.create!(
      user: user,
      language: spanish,
      word: "adios",
      definition: "goodbye"
    )
  end

  let!(:other_entry) do
    MyPersonalDict.create!(
      user: other,
      language: french,
      word: "merci",
      definition: "thanks"
    )
  end

  it "renders the page and only shows that user's entries" do
    get user_dictionary_path(user_id: user.id)

    expect(response).to have_http_status(:ok)
    # Title will be "Alice's Personal Dictionary" since there is no current_user
    expect(response.body).to include("Personal Dictionary")
    expect(response.body).to include("hola")
    expect(response.body).to include("adios")
    expect(response.body).not_to include("merci")
  end

  it "shows empty state when user has no dictionary entries" do
    user2 = User.create!(name: "NoDict", email: "nodict@example.com")

    get user_dictionary_path(user_id: user2.id)

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("No dictionary entries yet")
  end

  it "has a link back to Personal Posts" do
    get user_dictionary_path(user_id: user.id)

    expect(response.body).to include(user_posts_path(user_id: user.id))
    expect(response.body).to include("Personal Posts")
  end

  it "redirects to users index when user is missing" do
    get user_dictionary_path(user_id: 9_999_999)

    expect(response).to have_http_status(:redirect)
    expect(response).to redirect_to(users_path)
  end
end
