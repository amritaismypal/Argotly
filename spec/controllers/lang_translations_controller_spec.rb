require 'rails_helper'

describe LangTranslationsController, type: :controller do
  let(:user) { User.create!(name: 'Alice', email: 'alice@example.com') }
  let(:spanish) { Language.create!(name: "Spanish", code: "ES") }
  let(:post1) { Post.create!(content: 'chismosa', user_id: user.id, language_id: spanish.id) }

  describe 'Post /translate/:post_id' do
    it 'returns translated text' do
      allow(GoogleTranslateService).to receive(:translate).and_return('gossip')
      post :translate, params: { post_id: post1.id }
      expect(JSON.parse(response.body)['translated_text']).to eq('gossip')
    end

    it 'returns error for missing post' do
      post :translate, params: { post_id: 9999 }
      expect(response.status).to eq(404)
    end

    it 'returns error for translation api failure' do
      allow(GoogleTranslateService).to receive(:translate).and_raise(StandardError.new('API error'))
      post :translate, params: { post_id: post1.id }
      expect(response.status).to eq(422)
    end
  end
end
