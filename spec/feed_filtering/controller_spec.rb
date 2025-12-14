# no longer needed
# require 'rails_helper'

# RSpec.describe PostsController, type: :controller do
#   let!(:english) { Language.create!(name: "English", code: "EN") }
#   let!(:spanish) { Language.create!(name: "Spanish", code: "ES") }
#   let!(:user) { User.create!(name: "Alice", email: "alice@example.com") }

#   let!(:post_en) { Post.create!(content: "Hello world", user: user, language: english) }
#   let!(:post_es) { Post.create!(content: "Hola mundo", user: user, language: spanish) }

#   describe "GET #feed" do
#     it "returns all posts when no filters" do
#       get :feed
#       expect(assigns(:posts)).to match_array([post_en, post_es])
#     end

#     it "filters posts by language" do
#       get :feed, params: { language: "EN" }
#       expect(assigns(:posts)).to eq([post_en])
#     end

#     it "filters posts by query" do
#       get :feed, params: { query: "hola" }
#       expect(assigns(:posts)).to eq([post_es])
#     end

#     it "filters by both query and language" do
#       Post.create!(content: "Hola amigo", user: user, language: spanish)
#       get :feed, params: { query: "hola", language: "ES" }
#       expect(assigns(:posts).map(&:content)).to match_array(["Hola mundo", "Hola amigo"])
#     end
#   end
# end
