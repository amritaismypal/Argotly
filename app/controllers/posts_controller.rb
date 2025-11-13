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
  #new for argotly personal posts
  def user
    @user = User.find(params[:user_id])
    @posts = Post.where(user_id: @user.id).order(created_at: :desc)
    render :user
  end
end