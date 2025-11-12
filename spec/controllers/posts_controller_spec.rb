require 'rails_helper'

describe PostsController, type: :controller do
  let(:user) { User.create!(name: 'Alice', email: 'alice@example.com') }
  let(:spanish) { Language.create!(name: "Spanish", code: "ES") }
  let(:english) { Language.create!(name: "English", code: "EN") }
  let(:post1) { Post.create!(content: 'Test post', user_id: user.id, language_id: english.id, created_at: 3.days.ago) }
  let(:post2) { Post.create!(content: 'chismosa', user_id: user.id, language_id: spanish.id, created_at: 1.day.ago) }

  describe "Get /Feed" do
    before { get :feed }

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
end
