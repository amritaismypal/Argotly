require 'rails_helper'

describe LangTranslationsController, type: :controller do
  let(:user) { User.create!(name: 'Alice', email: 'alice@example.com', default_language: 'English') }
  let(:spanish) { Language.create!(name: "Spanish", code: "ES") }
  let(:english) { Language.create!(name: "English", code: "EN") }
  let(:french) { Language.create!(name: "French", code: "FR") }
  let(:post1) { Post.create!(content: 'chismosa', user_id: user.id, language_id: spanish.id) }
  let(:post2) { Post.create!(content: 'hello', user_id: user.id, language_id: english.id) }

  before do
    allow(controller).to receive(:current_user).and_return(user)
  end

  describe 'Post /translate/:post_id' do
    context "when post is not in user's default language" do
      it 'returns translated text' do
        allow(GoogleTranslateService).to receive(:translate).and_return('gossip')
        post :translate, params: { post_id: post1.id }
        expect(JSON.parse(response.body)['translated_text']).to eq('gossip')
      end
    end

    context "when post is in user's default language" do
      it 'returns available language list instead of automatically translating' do
        spanish
        french

        post :translate, params: { post_id: post2.id }

        response_body = JSON.parse(response.body)
        expect(response_body['is_default_language']).to be true

        codes = response_body['available_languages'].map { |lang| lang['code'] }
        expect(codes).to include('ES')
        expect(codes).to include('FR')
        expect(codes).to_not include('EN')
      end
    end

    it 'returns error for missing post' do
      post :translate, params: { post_id: 9999 }
      expect(response.status).to eq(404)
      expect(JSON.parse(response.body)['error']).to eq('Post not found')
    end

    it 'returns error for translation api failure' do
      allow(GoogleTranslateService).to receive(:translate).and_raise(StandardError.new('API error'))
      post :translate, params: { post_id: post1.id }
      expect(response.status).to eq(422)
    end
  end

  describe 'Post /translate/:post_id/to_target' do
    it 'translates to the desired target language' do
      allow(GoogleTranslateService).to receive(:translate).and_return('gossip')
      post :translate_to_target, params: { post_id: post1.id, target_language: 'English' }
      expect(JSON.parse(response.body)['translated_text']).to eq('gossip')
    end

    it 'returns error for invalid target language' do
      post :translate_to_target, params: { post_id: post1.id, target_language: 'Mandarin' }
      expect(response.status).to eq(400)
      expect(JSON.parse(response.body)['error']).to eq('Invalid target language')
    end

    it 'returns error for missing post' do
      post :translate_to_target, params: { post_id: 9999, target_language: 'English' }
      expect(response.status).to eq(404)
      expect(JSON.parse(response.body)['error']).to eq('Post not found')
    end

    it 'returns error for translation api failure' do
      allow(GoogleTranslateService).to receive(:translate).and_raise(StandardError.new('API error'))
      post :translate_to_target, params: { post_id: post1.id, target_language: 'English' }
      expect(response.status).to eq(422)
    end
  end
end
