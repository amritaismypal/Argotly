require 'rails_helper'

# boilerplate https://medium.com/@umerqaisar/the-ultimate-guide-to-rspec-testing-in-rails-models-and-controllers-3acd2a67f3cd
RSpec.describe MyPersonalDictsController, type: :request do
  let(:user) { User.create!(name: "Dave", email: "dave@example.com") }
  let(:language) { Language.create!(name: "Spanish", code: "ES") }
  let(:dict) { MyPersonalDict.create!(user: user, word: "chismosa", definition: "A woman who gossips", language: language) }

  context "Get /Index" do
    it "should render index page" do
      get user_language_path(user_id: user.id, language_id: language.id)
      expect(response).to have_http_status(:ok)
      expect(response).to render_template :index
      expect(assigns(:personal_dict)).to eq([dict])
    end
  end

  context "Get /New" do
    it "should render new page" do
      get new_my_personal_dict_path, params: { user_id: user.id }
      expect(response).to have_http_status(:ok)
      expect(response).to render_template :new
    end
  end

  context "Get /Edit" do
    it "should render edit page" do
      get edit_my_personal_dict_path(dict)
      expect(response).to have_http_status(:ok)
      expect(response).to render_template :edit
      expect(assigns(:word)).to eq(dict)
    end
  end

  context "Post /MyPersonalDict" do
    it "should create a word and definition with valid attributes" do
      post my_personal_dicts_path, params: {user_id: user.id, my_personal_dict: {language_id: language.id, word: 'Chismosa', definition: 'a woman who gossips'} }
      expect(response).to redirect_to user_language_path(user_id: user.id, language_id: language.id)
      expect(flash[:alert]).to eq 'Word added successfully'
    end

    it "should not create a word and definition with invalid attributes" do
      post my_personal_dicts_path, params: {user_id: user.id, my_personal_dict: {language_id: language.id, word: '', definition: 'a woman who gossips'} }
      expect(response).to render_template :index
      expect(flash.now[:alert]).to eq 'Word cannot be blank'
    end
  end

  context "Put /MyPersonalDict" do
    it "should update a word and definition with valid attributes" do
      put my_personal_dict_path(dict), params: {my_personal_dict: {definition: 'A person who gossips'} }
      expect(response).to redirect_to user_language_path(user_id: user.id, language_id: dict.language.id)
      expect(flash[:alert]).to eq 'Word updated successfully'
      expect(dict.reload.definition).to eq 'A person who gossips'
    end

    it "should not update a group with invalid attributes" do
      put my_personal_dict_path(dict), params: {my_personal_dict: {definition: ''} }
      expect(response).to render_template :edit
      expect(flash.now[:alert]).to eq 'Definition cannot be blank'
      expect(dict.reload.definition).to eq 'A woman who gossips'
    end
  end

  context "Delete /MyPersonalDict" do
    it "should destroy a word and definition" do
      delete my_personal_dict_path(dict)
      expect(response).to redirect_to user_language_path(user_id: user.id, language_id: dict.language.id)
      expect(flash[:alert]).to eq 'Word deleted successfully'
      expect(MyPersonalDict.exists?(dict.id)).to be_falsey
    end
  end
end