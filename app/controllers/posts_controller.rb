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
<<<<<<< HEAD
    @posts = Post.includes(:user).all.order(created_at: :desc)
=======
    @posts = Post.includes(:user, :language)
               .search(params[:query])
               .by_language(params[:language])
               .order(created_at: :desc)
>>>>>>> 515af0d (add rspec)
    render :index
  end
end