require "rails_helper"

RSpec.describe UsersController, type: :controller do
  let!(:user)    { User.create!(name: "Alice", email: "alice@example.com", default_language: "English") }
  let!(:other)   { User.create!(name: "Bob",   email: "bob@example.com",   default_language: "Spanish") }
  let!(:english) { Language.create!(name: "English", code: "EN") }
  let!(:spanish) { Language.create!(name: "Spanish", code: "ES") }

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

  describe "GET #index" do
    it "assigns all users and renders index" do
      get :index

      expect(response).to have_http_status(:ok)
      expect(response).to render_template(:index)
      expect(assigns(:users)).to match_array([user, other])
    end
  end

  describe "GET #show" do
    it "assigns the requested user and renders show" do
      get :show, params: { id: other.id }

      expect(response).to have_http_status(:ok)
      expect(response).to render_template(:show)
      expect(assigns(:user)).to eq(other)
    end
  end

  describe "GET #profile assigns related data" do
    let!(:english_post) do
      Post.create!(user: user, language: english, content: "Hello from Alice")
    end

    let!(:spanish_post) do
      Post.create!(user: user, language: spanish, content: "Hola de Alicia")
    end

    let!(:dict_entry_1) do
      MyPersonalDict.create!(
        user:       user,
        word:       "hola",
        definition: "hello",
        language:   "Spanish"
      )
    end

    let!(:dict_entry_2) do
      MyPersonalDict.create!(
        user:       user,
        word:       "adios",
        definition: "goodbye",
        language:   "Spanish"
      )
    end

    it "assigns posts newest first, available_language_codes, and dictionaries" do
      get :profile

      posts = assigns(:posts)
      expect(posts.map(&:id)).to eq([spanish_post.id, english_post.id])

      expect(assigns(:available_language_codes)).to match_array(%w[EN ES])
      expect(assigns(:dictionaries)).to match_array([dict_entry_1, dict_entry_2])
    end
  end

  describe "PATCH #update" do
    context "HTML format" do
      it "updates default_language and redirects to profile on success" do
        patch :update, params: { user: { default_language: "Spanish" } }

        expect(response).to redirect_to(profile_path)
        expect(flash[:notice]).to eq("Language updated!")
        expect(user.reload.default_language).to eq("Spanish")
      end

      it "renders edit when update fails (without needing an actual view)" do
        allow_any_instance_of(User).to receive(:update).and_return(false)

        expect(controller).to receive(:render).with(:edit)

        patch :update, params: { user: { default_language: "Spanish" } }
      end
    end

    context "JSON format" do
      it "returns success JSON when update succeeds" do
        patch :update, params: { user: { default_language: "Spanish" }, format: :json }

        expect(response.media_type).to eq("application/json")
        body = JSON.parse(response.body)
        expect(body["success"]).to eq(true)
      end

      it "returns error JSON when update fails" do
        allow_any_instance_of(User).to receive(:update).and_return(false)

        patch :update, params: { user: { default_language: "Spanish" }, format: :json }

        expect(response.media_type).to eq("application/json")
        expect(response).to have_http_status(:unprocessable_entity)
        body = JSON.parse(response.body)
        expect(body["success"]).to eq(false)
        expect(body["errors"]).to be_an(Array)
      end
    end
  end
end
