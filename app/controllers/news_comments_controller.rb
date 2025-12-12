class NewsCommentsController < ApplicationController
  before_action :require_login
  before_action :set_article
  before_action :set_comment, only: [:update, :destroy]
  before_action :authorize_user, only: [:update, :destroy]

  def create
    @comment = @article.news_comments.build(comment_params)
    @comment.user = current_user

    respond_to do |format|
      if @comment.save
        format.html { redirect_to feed_path(anchor: "news-article-#{@article.id}"), notice: 'Comment posted' }
        format.json { 
          html = render_to_string(partial: 'news/comment', locals: { comment: @comment }, formats: [:html])
          render json: { success: true, html: html } 
        }
      else
        format.html { redirect_to feed_path(anchor: "news-article-#{@article.id}"), notice: 'Unable to post comment' }
        format.json { render json: { success: false, errors: @comment.errors.full_messages }, status: :unprocessable_entity }
      end
    end
  end

  def update
    respond_to do |format|
      if @comment.update(comment_params)
        format.json { render json: { success: true, content: @comment.content } }
      else
        format.json { render json: { success: false, errors: @comment.errors.full_messages }, status: :unprocessable_entity }
      end
    end
  end

  def destroy
    @comment.soft_delete

    respond_to do |format|
      format.html { redirect_to feed_path(anchor: "news-article-#{@article.id}"), notice: 'Comment deleted' }
      format.json { render json: { success: true, message: 'Comment deleted' } }
    end
  end

  private

  def set_article
    @article = NewsArticle.find(params[:news_article_id])
  end

  def set_comment
    @comment = NewsComment.find(params[:id])
  end

  def authorize_user
    unless @comment.user_id == current_user&.id
      respond_to do |format|
        format.html { redirect_to feed_path, notice: 'Not authorized' }
        format.json { render json: { success: false, error: 'Not authorized' }, status: :forbidden }
      end
      return false
    end
  end

  def comment_params
    params.require(:news_comment).permit(:content, :parent_id)
  end
end
