require "rails_helper"

RSpec.describe UsersController, type: :controller do
  let!(:user) { User.create!(name: "Alice", email: "alice@example.com", default_language: "English") }
  let!(:english) { Language.create!(name: "English", code: "EN") }

  before do
    allow_any_instance_of(ApplicationController).to receive(:current_user).and_return(user)
  end

  describe "GET #profile" do
    it "returns http success" do
      get :profile
      expect(response).to have_http_status(:ok)
      expect(assigns(:user)).to eq(user)
    end

    it "filters posts by language" do
      Post.create!(user: user, language: english, content: "Hello")
      get :profile, params: { languages: ["EN"] }
      expect(assigns(:posts).pluck(:content)).to include("Hello")
    end
  end

end
