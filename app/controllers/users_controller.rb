class UsersController < ApplicationController
  def index
    @users = User.all
  end

  def show
    @user = User.find(params[:id])
  end

<<<<<<< HEAD
  #new for argotly (personal posts)
  def personal_posts
    @users = User.all.order(created_at: :desc)
=======
<<<<<<< HEAD
  #new for argotly (feed)
  def feed
    @users = User.search(params[:query])
=======
  #new for argotly (personal posts)
  def personal_posts
    @users = User.all.order(created_at: :desc)
>>>>>>> 3c4f450 (Set up Posts DB and logic -> currently there is a timezone issue where the dates of posts are showing one day after when they were actually created)
>>>>>>> 5ed2fb0 (Set up Posts DB and logic -> currently there is a timezone issue where the dates of posts are showing one day after when they were actually created)
    render :index
  end
end