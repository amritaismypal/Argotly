require "rails_helper"

RSpec.describe "Personal Posts", type: :request do
  let!(:language) { Language.create!(name: "English", code: "EN") }
  let!(:user)     { User.create!(name: "Alice", email: "alice@example.com") }
  let!(:other)    { User.create!(name: "Bob",   email: "bob@example.com") }

  let!(:alice_post_1) do
    Post.create!(user: user, language: language, content: "Hello from Alice 1")
  end

  let!(:alice_post_2) do
    Post.create!(user: user, language: language, content: "Hello from Alice 2")
  end

  let!(:bob_post) do
    Post.create!(user: other, language: language, content: "Bob should not appear")
  end

  it "renders the page and only shows that user's posts" do
    get user_posts_path(user_id: user.id)

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("Your Personal Posts")
    expect(response.body).to include("Hello from Alice 1")
    expect(response.body).to include("Hello from Alice 2")
    expect(response.body).not_to include("Bob should not appear")
  end

  it "shows empty state when user has no posts" do
    user2 = User.create!(name: "NoPosts", email: "noposts@example.com")

    get user_posts_path(user_id: user2.id)

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("No posts yet")
  end

  it "has a link to Personal Dictionary" do
    get user_posts_path(user_id: user.id)

    # Just check the path string is present in the HTML
    expect(response.body).to include(user_dictionary_path(user_id: user.id))
    expect(response.body).to include("Personal Dictionary")
  end
end
