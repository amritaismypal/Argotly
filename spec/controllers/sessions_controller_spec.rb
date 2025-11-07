require 'rails_helper'

RSpec.describe SessionsController, type: :controller do
  before do
    OmniAuth.config.test_mode = true
  end

  after do
    OmniAuth.config.test_mode = false
    OmniAuth.config.mock_auth[:google_oauth2] = nil
  end

  let(:auth_hash) do
    OmniAuth::AuthHash.new({
      provider: 'google_oauth2',
      uid: '123545',
      info: {
        email: 'test.user@example.com',
        name: 'Test User'
      }
    })
  end

  describe 'GET #create (OmniAuth callback)' do
    it 'creates a new user when one does not exist and sets the session' do
      OmniAuth.config.mock_auth[:google_oauth2] = auth_hash
      request.env['omniauth.auth'] = OmniAuth.config.mock_auth[:google_oauth2]

      expect {
        get :create, params: { provider: 'google_oauth2' }
      }.to change(User, :count).by(1)

      user = User.find_by(email: 'test.user@example.com')
      expect(session[:user_id]).to eq(user.id)
      expect(response).to redirect_to(root_path)
      expect(flash[:notice]).to match(/Signed in as/)
    end

    it 'does not create a duplicate user if one with the same email exists' do
      existing = User.create!(email: 'test.user@example.com', name: 'Existing')
      OmniAuth.config.mock_auth[:google_oauth2] = auth_hash
      request.env['omniauth.auth'] = OmniAuth.config.mock_auth[:google_oauth2]

      expect {
        get :create, params: { provider: 'google_oauth2' }
      }.not_to change(User, :count)

      expect(session[:user_id]).to eq(existing.id)
      expect(response).to redirect_to(root_path)
    end
  end

  describe 'GET #destroy (logout)' do
    it 'clears the session and redirects to root' do
      user = User.create!(email: 'logout.user@example.com', name: 'Logout')
      # simulate a logged in user
      session[:user_id] = user.id

      get :destroy

      expect(session[:user_id]).to be_nil
      expect(response).to redirect_to(root_path)
      expect(flash[:notice]).to match(/Signed out successfully/) 
    end

    it 'still redirects when no user is logged in' do
      session.delete(:user_id)

      get :destroy

      expect(session[:user_id]).to be_nil
      expect(response).to redirect_to(root_path)
    end
  end
end
