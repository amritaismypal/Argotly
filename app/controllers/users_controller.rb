class UsersController < ApplicationController
  def index
    @users = User.all
  end

  def show
    @user = User.find(params[:id])
  end

  #new for argotly (feed)
  def feed
    @movies = Movie.all.order(release_date: :desc)
    render :feed
  end
end