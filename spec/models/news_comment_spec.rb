require 'rails_helper'

RSpec.describe NewsComment, type: :model do
  let(:user) { User.create!(name: 'Alice', email: 'alice@example.com') }
  let(:article) { NewsArticle.create!(title: 'Test', description: 'desc', language: 'EN') }
  let(:comment) { described_class.new(content: 'Nice article', user: user, news_article: article) }

  it 'is valid with valid attributes' do
    expect(comment).to be_valid
  end

  it 'is invalid without content (not deleted)' do
    comment.content = nil
    expect(comment).not_to be_valid
    expect(comment.errors[:content]).to include("can't be blank")
  end

  it 'belongs to news_article' do
    assoc = described_class.reflect_on_association(:news_article)
    expect(assoc.macro).to eq(:belongs_to)
  end

  it 'belongs to user' do
    assoc = described_class.reflect_on_association(:user)
    expect(assoc.macro).to eq(:belongs_to)
  end

  it 'belongs to parent (optional)' do
    assoc = described_class.reflect_on_association(:parent)
    expect(assoc.macro).to eq(:belongs_to)
    expect(assoc.options[:optional]).to be true
  end

  it 'has many replies' do
    assoc = described_class.reflect_on_association(:replies)
    expect(assoc.macro).to eq(:has_many)
  end

  describe '#soft_delete' do
    it 'sets deleted_at and clears content' do
      comment.save!
      comment.soft_delete
      expect(comment.deleted_at).not_to be_nil
      expect(comment.content).to be_nil
      expect(comment).to be_deleted
    end
  end

  describe '#deleted?' do
    it 'returns true if deleted_at is set' do
      comment.save!
      comment.soft_delete
      expect(comment.deleted?).to be true
    end
    it 'returns false if deleted_at is nil' do
      comment.save!
      expect(comment.deleted?).to be false
    end
  end

  describe '#not_deleted?' do
    it 'returns true if not deleted' do
      comment.save!
      expect(comment.not_deleted?).to be true
    end
    it 'returns false if deleted' do
      comment.save!
      comment.soft_delete
      expect(comment.not_deleted?).to be false
    end
  end

  describe 'replies association' do
    it 'can have replies' do
      comment.save!
      reply = described_class.create!(content: 'Reply', user: user, news_article: article, parent: comment)
      expect(comment.replies).to include(reply)
    end
    it 'nullifies replies on parent delete' do
      comment.save!
      reply = described_class.create!(content: 'Reply', user: user, news_article: article, parent: comment)
      comment.destroy
      reply.reload
      expect(reply.parent).to be_nil
    end
  end
end
