class UsersController < ApplicationController
  before_action :require_login, only: [:profile]

  def index
    @users = User.all
  end

  def show
    @user = User.find(params[:id])
  end
  
  # User's own profile page
  def profile
    @user = current_user
    @posts = @user.posts.order(created_at: :desc)
    @dictionaries = @user.my_personal_dicts
                          .order(created_at: :desc)
  end
  
  #new for argotly (personal posts)
  def personal_posts
    @users = User.all.order(created_at: :desc)
    render :index
  end
end