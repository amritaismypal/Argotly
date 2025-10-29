require 'rails_helper'

RSpec.describe "users/index.html.erb", type: :view do
  before do
    @user1 = User.create!(name: "Alice", email: "alice@example.com")
    @user2 = User.create!(name: "Bob", email: "bob@example.com")

    assign(:users, [@user1, @user2])
  end

  it "displays each user's name with a link" do
    render

    expect(rendered).to have_link("Alice", href: user_path(@user1))
    expect(rendered).to have_link("Bob", href: user_path(@user2))
  end

  it "shows placeholder text for missing bio" do
    render

    expect(rendered).to include("Alice — Lorem ipsum dolor sit amet")
    expect(rendered).to include("Bob — Lorem ipsum dolor sit amet")
  end

  it "includes translation action links" do
    render

    # 6 per user (x2 users = 12 total)
    expect(rendered.scan(/Translate/).count).to eq(12)
  end

  it "has a Back to movies button" do
    render
    expect(rendered).to have_link("Back to movies", href: movies_path)
  end
end
