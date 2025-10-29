class MyPersonalDictsController < ApplicationController
  before_action :set_user
  before_action :set_language

  def index
    @words = MyPersonalDict.where(user: @user, language: @language)
  end

  private

  def set_user
    @user = User.find(params[:user_id])
  end

  def set_language
    @language = params[:language]
  end
end