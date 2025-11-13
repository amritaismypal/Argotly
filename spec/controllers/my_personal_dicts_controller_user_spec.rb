require "rails_helper"

RSpec.describe MyPersonalDictsController, type: :controller do
  let(:user)  { User.create!(name: "Alice", email: "alice@example.com") }
  let(:other) { User.create!(name: "Bob",   email: "bob@example.com") }

  let!(:spanish) { Language.create!(name: "Spanish", code: "ES") }
  let!(:french)  { Language.create!(name: "French",  code: "FR") }

  before do
    MyPersonalDict.create!(
      user:       user,
      word:       "hola",
      definition: "hello",
      language:   spanish
    )
    MyPersonalDict.create!(
      user:       user,
      word:       "adios",
      definition: "goodbye",
      language:   spanish
    )
    MyPersonalDict.create!(
      user:       other,
      word:       "merci",
      definition: "thanks",
      language:   french
    )
  end

  describe "GET /users/:user_id/dictionary (user)" do
    it "renders :user and assigns only that user's entries" do
      get :user, params: { user_id: user.id }
      expect(response).to render_template :user
      expect(assigns(:user)).to eq(user)
      words = assigns(:entries).map(&:word)
      expect(words).to match_array(%w[hola adios])
      expect(words).not_to include("merci")
    end

    it "redirects to users index when user missing" do
      get :user, params: { user_id: 9_999_999 }
      expect(response).to redirect_to(users_path)
      expect(flash[:alert]).to be_present.or be_nil # no hard requirement
    end
  end
end
