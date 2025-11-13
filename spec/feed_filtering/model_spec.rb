require 'rails_helper'

RSpec.describe Post, type: :model do
  let!(:english) { Language.create!(name: "English", code: "EN") }
  let!(:spanish) { Language.create!(name: "Spanish", code: "ES") }
  let!(:user) { User.create!(name: "Alice", email: "alice@example.com") }

  let!(:post_en) { Post.create!(content: "Hello world", user: user, language: english) }
  let!(:post_es) { Post.create!(content: "Hola mundo", user: user, language: spanish) }

  describe ".search" do
    it "returns posts matching the query (case-insensitive)" do
      results = Post.search("hello")
      expect(results).to include(post_en)
      expect(results).not_to include(post_es)
    end

    it "returns all posts when query is empty" do
      expect(Post.search(nil)).to include(post_en, post_es)
    end
  end

  describe ".by_language" do
    it "returns posts matching the given language code" do
      results = Post.by_language("ES")
      expect(results).to include(post_es)
      expect(results).not_to include(post_en)
    end

    it "returns all posts when language is empty" do
      expect(Post.by_language(nil)).to include(post_en, post_es)
    end
  end

  describe "combined scopes" do
    it "filters by both query and language" do
      Post.create!(content: "Hola amigos", user: user, language: spanish)
      results = Post.search("hola").by_language("ES")
      expect(results.map(&:content)).to contain_exactly("Hola mundo", "Hola amigos")
    end
  end
end
