require 'rails_helper'

RSpec.describe NewsArticle, type: :model do
  let(:article) { described_class.new(title: 'Test Title', description: 'Test Description', language: 'EN') }

  it 'is valid with valid attributes' do
    expect(article).to be_valid
  end

  it 'is invalid without a title' do
    article.title = nil
    expect(article).not_to be_valid
    expect(article.errors[:title]).to include("can't be blank")
  end

  it 'has many news_comments' do
    assoc = described_class.reflect_on_association(:news_comments)
    expect(assoc.macro).to eq(:has_many)
  end

  describe '.search' do
    let!(:a1) { described_class.create!(title: 'Breaking News', description: 'Politics', language: 'EN') }
    let!(:a2) { described_class.create!(title: 'Tech', description: 'Latest gadgets', language: 'EN') }

    it 'returns articles matching the query in title' do
      expect(described_class.search('Break')).to include(a1)
      expect(described_class.search('Tech')).to include(a2)
    end

    it 'returns articles matching the query in description' do
      expect(described_class.search('gadgets')).to include(a2)
    end

    it 'returns all if query is blank' do
      expect(described_class.search(nil)).to match_array([a1, a2])
    end
  end

  describe '.by_language' do
    let!(:a1) { described_class.create!(title: 'EN News', description: 'desc', language: 'EN') }
    let!(:a2) { described_class.create!(title: 'ES News', description: 'desc', language: 'ES') }

    it 'returns articles matching the language' do
      expect(described_class.by_language('EN')).to include(a1)
      expect(described_class.by_language('ES')).to include(a2)
    end

    it 'returns all if language is blank' do
      expect(described_class.by_language(nil)).to match_array([a1, a2])
    end
  end
end
