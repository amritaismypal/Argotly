class MyPersonalDictsController < ApplicationController
  def index
    @user = User.find(params[:user_id])
    @language = Language.find(params[:language_id])
    @personal_dict = MyPersonalDict.where(user: @user, language: @language)
  end

  def new
    # default: render 'new' template
  end

  def create
    @word = MyPersonalDict.new(dict_params)
    @word.user_id = params[:user_id]

    if @word.save
      flash[:alert] = 'Word added successfully'
      redirect_to user_language_path(user_id: @word.user_id, language: @word.language)
    else
      @user = User.find(params[:user_id])
      @language = @word.language || params[:my_personal_dict][:language]
      @personal_dict = MyPersonalDict.where(user: @user, language: @language)
      flash.now[:alert] = @word.errors.full_messages.first # https://apidock.com/rails/ActiveRecord/Errors/full_messages
      render :index
    end
  end

  def edit
    @word = MyPersonalDict.find(params[:id])
  end

  def update
    @word = MyPersonalDict.find(params[:id])
    if @word.update(dict_update_params)
      flash[:alert] = 'Word updated successfully'
      redirect_to user_language_path(user_id: @word.user_id, language: @word.language)
    else
      flash.now[:alert] = @word.errors.full_messages.first
      render :edit
    end
  end

  def destroy
    @word = MyPersonalDict.find(params[:id])
    language = @word.language
    user_id = @word.user_id
    @word.destroy
    flash[:alert] = 'Word deleted successfully'
    redirect_to user_language_path(user_id: user_id, language: language)
  end

  def dict_params
    params.require(:my_personal_dict).permit(:language_id, :word, :definition)
  end
  
  def dict_update_params
    params.require(:my_personal_dict).permit(:definition)
  end

  def user
    @user    = User.find(params[:user_id])
    @entries = MyPersonalDict.
      includes(:language).
      where(user_id: @user.id).
      order(created_at: :desc)
    render :user
  rescue ActiveRecord::RecordNotFound
    redirect_to users_path, alert: "User not found"
  end

   
end