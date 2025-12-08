require 'rails_helper'

RSpec.describe NewsCommentsController, type: :controller do
  let(:user) { User.create!(name: 'Alice', email: 'alice@example.com') }
  let(:other_user) { User.create!(name: 'Bob', email: 'bob@example.com') }
  let(:article) { NewsArticle.create!(title: 'Test', description: 'desc', language: 'EN') }
  let(:comment) { NewsComment.create!(content: 'Nice article', user: user, news_article: article) }

  before do
    allow(controller).to receive(:current_user).and_return(user)
  end

  describe 'POST #create' do
    render_views
    
    it 'creates a comment and returns success (HTML)' do
      post :create, params: { news_article_id: article.id, news_comment: { content: 'Great!', parent_id: nil } }, format: :html
      expect(response).to redirect_to(feed_path(anchor: "news-article-#{article.id}"))
      expect(flash[:notice]).to eq('Comment posted')
      expect(article.news_comments.last.content).to eq('Great!')
    end

    it 'creates a comment and returns success (JSON)' do
      post :create, params: { news_article_id: article.id, news_comment: { content: 'Great!', parent_id: nil } }, format: :json
      expect(response).to have_http_status(:ok)
      body = JSON.parse(response.body)
      expect(body['success']).to be true
      expect(body['html']).to include('Great!')
    end

    it 'returns error if comment invalid (HTML)' do
      post :create, params: { news_article_id: article.id, news_comment: { content: nil } }, format: :html
      expect(response).to redirect_to(feed_path(anchor: "news-article-#{article.id}"))
      expect(flash[:alert]).to eq('Unable to post comment')
    end

    it 'returns error if comment invalid (JSON)' do
      post :create, params: { news_article_id: article.id, news_comment: { content: nil } }, format: :json
      expect(response).to have_http_status(:unprocessable_entity)
      body = JSON.parse(response.body)
      expect(body['success']).to be false
      expect(body['errors']).to include("Content can't be blank")
    end
  end

  describe 'PATCH #update' do
    it 'updates comment if authorized (JSON)' do
      patch :update, params: { news_article_id: article.id, id: comment.id, news_comment: { content: 'Updated!' } }, format: :json
      expect(response).to have_http_status(:ok)
      body = JSON.parse(response.body)
      expect(body['success']).to be true
      expect(body['content']).to eq('Updated!')
      expect(comment.reload.content).to eq('Updated!')
    end

    it 'returns error if update fails (JSON)' do
      patch :update, params: { news_article_id: article.id, id: comment.id, news_comment: { content: nil } }, format: :json
      expect(response).to have_http_status(:unprocessable_entity)
      body = JSON.parse(response.body)
      expect(body['success']).to be false
      expect(body['errors']).to include("Content can't be blank")
    end

    it 'returns forbidden if not authorized (JSON)' do
      allow(controller).to receive(:current_user).and_return(other_user)
      patch :update, params: { news_article_id: article.id, id: comment.id, news_comment: { content: 'Updated!' } }, format: :json
      expect(response).to have_http_status(:forbidden)
      body = JSON.parse(response.body)
      expect(body['success']).to be false
      expect(body['error']).to eq('Not authorized')
    end
  end

  describe 'DELETE #destroy' do
    it 'soft deletes comment if authorized (HTML)' do
      delete :destroy, params: { news_article_id: article.id, id: comment.id }, format: :html
      expect(response).to redirect_to(feed_path(anchor: "news-article-#{article.id}"))
      expect(flash[:notice]).to eq('Comment deleted')
      expect(comment.reload).to be_deleted
    end

    it 'soft deletes comment if authorized (JSON)' do
      delete :destroy, params: { news_article_id: article.id, id: comment.id }, format: :json
      expect(response).to have_http_status(:ok)
      body = JSON.parse(response.body)
      expect(body['success']).to be true
      expect(body['message']).to eq('Comment deleted')
      expect(comment.reload).to be_deleted
    end

    it 'returns forbidden if not authorized (JSON)' do
      allow(controller).to receive(:current_user).and_return(other_user)
      delete :destroy, params: { news_article_id: article.id, id: comment.id }, format: :json
      expect(response).to have_http_status(:forbidden)
      body = JSON.parse(response.body)
      expect(body['success']).to be false
      expect(body['error']).to eq('Not authorized')
    end
  end

  describe 'authorization' do
    it 'redirects to feed with alert if not authorized (HTML)' do
      allow(controller).to receive(:current_user).and_return(other_user)
      patch :update, params: { news_article_id: article.id, id: comment.id, news_comment: { content: 'Updated!' } }, format: :html
      expect(response).to redirect_to(feed_path)
      expect(flash[:alert]).to eq('Not authorized')
    end
  end

  describe 'error handling' do
    it 'returns not found if article missing' do
      expect { 
        post :create, params: { news_article_id: 99999, news_comment: { content: 'Test' } }, format: :json 
      }.to raise_error(ActiveRecord::RecordNotFound)
    end
    it 'returns not found if comment missing' do
      expect {
        patch :update, params: { news_article_id: article.id, id: 99999, news_comment: { content: 'Test' } }, format: :json
      }.to raise_error(ActiveRecord::RecordNotFound)
    end
  end
end
