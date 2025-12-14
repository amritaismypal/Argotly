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
        email: 'marlee@example.com',
        name: 'Marlee',
        image: 'https://example.com/photo.jpg'
      }
    })
  end

  describe 'GET #create (OmniAuth callback)' do
    context 'with valid authentication data' do
      it 'creates a new user when one does not exist and sets the session' do
        OmniAuth.config.mock_auth[:google_oauth2] = auth_hash
        request.env['omniauth.auth'] = auth_hash

        expect {
          get :create, params: { provider: 'google_oauth2' }
        }.to change(User, :count).by(1)

        user = User.find_by(email: 'marlee@example.com')
        expect(user).to be_present
        expect(user.name).to eq('Marlee')
        expect(session[:user_id]).to eq(user.id)
        expect(session[:user_name]).to eq('Marlee')
        expect(session[:user_email]).to eq('marlee@example.com')
        expect(session[:user_image]).to eq('https://example.com/photo.jpg')
        expect(response).to redirect_to(root_path)
        expect(flash[:notice]).to match(/Signed in as Marlee/)
      end

      it 'does not create a duplicate user if one with the same email exists' do
        existing = User.create!(email: 'marlee@example.com', name: 'Existing')
        OmniAuth.config.mock_auth[:google_oauth2] = auth_hash
        request.env['omniauth.auth'] = auth_hash

        expect {
          get :create, params: { provider: 'google_oauth2' }
        }.not_to change(User, :count)

        expect(session[:user_id]).to eq(existing.id)
        expect(session[:user_name]).to eq('Marlee')
        expect(session[:user_email]).to eq('marlee@example.com')
        expect(response).to redirect_to(root_path)
      end

      it 'updates the name of an existing user if changed' do
        existing = User.create!(email: 'marlee@example.com', name: 'Old Name')
        OmniAuth.config.mock_auth[:google_oauth2] = auth_hash
        request.env['omniauth.auth'] = auth_hash

        get :create, params: { provider: 'google_oauth2' }

        existing.reload
        expect(existing.name).to eq('Marlee')
        expect(session[:user_id]).to eq(existing.id)
      end

      it 'handles authentication without a name (using nickname)' do
        auth_without_name = OmniAuth::AuthHash.new({
          provider: 'google_oauth2',
          uid: '123546',
          info: {
            email: 'nickname@example.com',
            nickname: 'Nickname User'
          }
        })
        request.env['omniauth.auth'] = auth_without_name

        expect {
          get :create, params: { provider: 'google_oauth2' }
        }.to change(User, :count).by(1)

        user = User.find_by(email: 'nickname@example.com')
        expect(user.name).to eq('Nickname User')
        expect(flash[:notice]).to match(/Signed in as Nickname User/)
      end

      it 'handles authentication without name or nickname' do
        auth_no_name = OmniAuth::AuthHash.new({
          provider: 'google_oauth2',
          uid: '123547',
          info: {
            email: 'noname@example.com'
          }
        })
        request.env['omniauth.auth'] = auth_no_name

        expect {
          get :create, params: { provider: 'google_oauth2' }
        }.to change(User, :count).by(1)

        user = User.find_by(email: 'noname@example.com')
        expect(user.name).to be_nil
        expect(session[:user_id]).to eq(user.id)
        expect(flash[:notice]).to match(/Signed in as noname@example.com/)
      end

      it 'does not save user if no changes were made' do
        existing = User.create!(email: 'marlee@example.com', name: 'Marlee')
        expect(existing).not_to receive(:save!)
        
        request.env['omniauth.auth'] = auth_hash

        get :create, params: { provider: 'google_oauth2' }

        expect(session[:user_id]).to eq(existing.id)
      end
    end

    context 'with missing or invalid authentication data' do
      it 'redirects with an alert when auth is blank' do
        request.env['omniauth.auth'] = nil

        expect {
          get :create, params: { provider: 'google_oauth2' }
        }.not_to change(User, :count)

        expect(response).to redirect_to(root_path)
        expect(flash[:alert]).to eq('Authentication failed: no data returned.')
      end

      it 'redirects with an alert when auth info is blank' do
        bad_auth = OmniAuth::AuthHash.new({
          provider: 'google_oauth2',
          uid: '123548'
        })
        request.env['omniauth.auth'] = bad_auth

        expect {
          get :create, params: { provider: 'google_oauth2' }
        }.not_to change(User, :count)

        expect(response).to redirect_to(root_path)
        expect(flash[:alert]).to eq('Authentication failed: no data returned.')
      end

      it 'handles errors during user creation gracefully' do
        request.env['omniauth.auth'] = auth_hash
        allow(User).to receive(:find_or_initialize_by).and_raise(StandardError.new('Database error'))

        expect {
          get :create, params: { provider: 'google_oauth2' }
        }.not_to change(User, :count)

        expect(response).to redirect_to(root_path)
        expect(flash[:alert]).to eq('Authentication error, please try again.')
      end
    end
  end

  describe 'GET #destroy (logout)' do
    it 'clears all session data and redirects to root' do
      user = User.create!(email: 'logout.user@example.com', name: 'Logout')
      session[:user_id] = user.id
      session[:user_name] = 'Logout'
      session[:user_email] = 'logout.user@example.com'
      session[:user_image] = 'https://example.com/image.jpg'

      get :destroy

      expect(session[:user_id]).to be_nil
      expect(session[:user_name]).to be_nil
      expect(session[:user_email]).to be_nil
      expect(session[:user_image]).to be_nil
      expect(response).to redirect_to(root_path)
      expect(flash[:notice]).to eq('Signed out successfully.') 
    end

    it 'still redirects when no user is logged in' do
      session.delete(:user_id)

      get :destroy

      expect(session[:user_id]).to be_nil
      expect(response).to redirect_to(root_path)
      expect(flash[:notice]).to eq('Signed out successfully.')
    end
  end
end
