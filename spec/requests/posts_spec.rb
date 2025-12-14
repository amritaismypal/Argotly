require "rails_helper"

RSpec.describe "Posts", type: :request do
  describe "GET /posts/:id when post does not exist" do
    it "redirects to posts index with an alert" do
      get post_path(id: 999_999)

      expect(response).to redirect_to(posts_path)
      follow_redirect!

      expect(response.body).to include("Post not found")
    end
  end
end
