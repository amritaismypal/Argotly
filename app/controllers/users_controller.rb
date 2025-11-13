class UsersController < ApplicationController
  def index
    @users = User.all
  end

  def show
    @user = User.find(params[:id])
  end
  
  #new for argotly (personal posts)
  def personal_posts
    @users = User.all.order(created_at: :desc)
    render :index
  end
end