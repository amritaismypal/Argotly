require 'rails_helper'

describe 'Translate Post', type: :request do
  let(:user) { User.create!(name: 'Alice', email: 'alice@example.com') }
  let(:spanish) { Language.create!(name: "Spanish", code: "ES") }
  let(:post1) { Post.create!(content: 'chismosa', user_id: user.id, language_id: spanish.id) }

  it 'translates a post to English' do
    allow(GoogleTranslateService).to receive(:translate).and_return('gossip')
    post "/translate/#{post1.id}"
    expect(JSON.parse(response.body)['translated_text']).to eq('gossip')
  end
end
