require "rails_helper"

RSpec.describe PostsController, type: :controller do
  let(:user)  { User.create!(name: "Alice", email: "alice@example.com") }
  let(:other) { User.create!(name: "Bob",   email: "bob@example.com") }

  let(:spanish) { Language.create!(name: "Spanish", code: "ES") }
  let(:english) { Language.create!(name: "English", code: "EN") }

  describe "GET /feed" do
    let!(:post1) do
      Post.create!(
        content: "Test post",
        user: user,
        language: english,
        created_at: 3.days.ago
      )
    end

    let!(:post2) do
      Post.create!(
        content: "chismosa",
        user: user,
        language: spanish,
        created_at: 1.day.ago
      )
    end

    before do
      # Stub the Guardian API call that happens in the feed action
      stub_request(:get, /content\.guardianapis\.com/)
        .to_return(
          status: 200,
          body: '{"response":{"results":[]}}',
          headers: { 'Content-Type' => 'application/json' }
        )
      # Stub the WorldNews API call
      stub_request(:get, /api\.worldnewsapi\.com/)
        .to_return(
          status: 200,
          body: '{"news":[]}',
          headers: { 'Content-Type' => 'application/json' }
        )
      get :feed
    end

    it "returns a successful response" do
      expect(response).to be_successful
    end

    it "renders the index template" do
      expect(response).to render_template(:index)
    end

    it "assigns posts in descending order to @posts" do
      expect(assigns(:posts)).to eq([post2, post1])
    end
  end

  describe "GET /users/:user_id/posts (user)" do
    before do
      Post.create!(user: user,  language: english, content: "Alice 1")
      Post.create!(user: user,  language: english, content: "Alice 2")
      Post.create!(user: other, language: english, content: "Bob 1")
    end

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
