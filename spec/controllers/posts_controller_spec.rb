require "rails_helper"

RSpec.describe PostsController, type: :controller do
  let(:user)  { User.create!(name: "Alice", email: "alice@example.com") }
  let(:other) { User.create!(name: "Bob",   email: "bob@example.com") }

  before do
    # If Post validates presence of language on your branch, keep these two lines:
    lang = Language.create!(name: "English")
    Post.create!(user: user,  language: lang, content: "Alice 1")
    Post.create!(user: user,  language: lang, content: "Alice 2")
    Post.create!(user: other, language: lang, content: "Bob 1")
  end

  describe "GET /users/:user_id/posts (user)" do
    it "renders :user and assigns only that user's posts" do
      get :user, params: { user_id: user.id }
      expect(response).to render_template :user
      expect(assigns(:user)).to eq(user)
      expect(assigns(:posts).map(&:content)).to match_array(["Alice 1", "Alice 2"])
    end

    it "raises 404 for missing user" do
      expect {
        get :user, params: { user_id: 9_999_999 }
      }.to raise_error(ActiveRecord::RecordNotFound)
    end
  end
end
