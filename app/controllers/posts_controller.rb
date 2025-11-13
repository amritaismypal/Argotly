class PostsController < ApplicationController
  def index
    @posts = Post.all
  end

  def show
    @post = Post.find(params[:id])
    @user = @post.user
  end

  #new for argotly (feed)
  def feed
    @posts = Post.includes(:user, :language)
               .search(params[:query])
               .by_language(params[:language])
               .order(created_at: :desc)
    render :index
  end
end