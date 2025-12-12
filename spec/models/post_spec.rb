require 'rails_helper'

describe Post, type: :model do
  let(:post) { Post.new }

  let(:valid_user) { User.create!(name: 'Alice', email: 'alice@example.com') }
  let(:valid_language) { Language.create!(name: "English", code: "EN") }

  describe 'associations' do
    it 'belongs to a user' do
      expect(post).to respond_to(:user)
    end

    it 'belongs to a language' do
      expect(post).to respond_to(:language)
    end
  end

  describe 'validations' do
    it 'is valid with necessary attributes' do
      post = Post.new(
        user: valid_user,
        language: valid_language,
        content: "This is valid content."
      )
      expect(post).to be_valid
    end

    it 'is invalid without a user' do
      post = Post.new(
        language: valid_language,
        content: "Missing user")
      
      expect(post).not_to be_valid
      expect(post.errors[:user]).to include("can't be blank")
    end
   
    it 'is invalid without content' do
      post = Post.new(
        user: valid_user,
        language: valid_language)
      
      expect(post).not_to be_valid
      expect(post.errors[:content]).to include("can't be blank")
    end
        
    it 'is valid when content is at most MAX_CONTENT_LENGTH characters' do
      post = Post.new(
        user: valid_user,
        language: valid_language,
        content: "a" * Post::MAX_CONTENT_LENGTH
      )
      expect(post).to be_valid
    end

    it 'is invalid when content is longer than MAX_CONTENT_LENGTH characters' do
      post = Post.new(
        user: valid_user,
        language: valid_language,
        content: "a" * (Post::MAX_CONTENT_LENGTH + 1)
      )
      expect(post).not_to be_valid
      expect(post.errors[:content]).to be_present
    end

  end
end
