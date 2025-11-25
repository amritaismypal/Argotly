class MyPersonalDictsController < ApplicationController
  def index
    @user = User.find(params[:user_id])
    @language = Language.find(params[:language_id])
    @personal_dict = MyPersonalDict.where(user: @user.id, language: @language.name)
  end

  def new
    # default: render 'new' template
  end

  def create
    @word = MyPersonalDict.new(dict_params)
    @word.user_id = params[:user_id]

    if @word.language.blank? && params.dig(:my_personal_dict, :language_id).present?
      lang = Language.find_by(id: params[:my_personal_dict][:language_id])
      @word.language = lang.name if lang
    end
    if @word.language.blank?
      @word.errors.add(:language, "cannot be blank")
    end
    if @word.errors.empty? && @word.save
      flash[:dict_notice] = "Word added successfully"
    else
      flash[:dict_alert] = @word.errors.full_messages.first

      # # Fallback for failed create – reuse index-style view
      # @user     = User.find(params[:user_id])
      # language_str =
      #   @word.language.presence ||
      #   params.dig(:my_personal_dict, :language) ||
      #   params[:language]

      # @language = Language.find_by(name: language_str) || Language.find_by(code: language_str)
      # @personal_dict = MyPersonalDict.where(user_id: @user.id, language: language_str)

      # flash.now[:alert] = @word.errors.full_messages.first
      # render :index
    end
    redirect_to profile_path


  end

  def edit
    @word = MyPersonalDict.find(params[:id])
  end

  def update
    @word = MyPersonalDict.find(params[:id])
    if @word.update(dict_update_params)
      flash[:dict_notice] = 'Word updated successfully'
    else
      flash.now[:alert] = @word.errors.full_messages.first
      render :edit
    end
    redirect_to profile_path

  end

  def destroy
    @word = MyPersonalDict.find(params[:id])
    # user_id = @word.user_id
    if @word.destroy
      flash[:alert] = 'Word deleted successfully'
    else
      flash[:dict_alert] = "could not delete word"
  end
    redirect_to profile_path
end
  def dict_params
    params.require(:my_personal_dict).permit(:language, :word, :definition) 
  end
  
  def dict_update_params
    params.require(:my_personal_dict).permit(:word, :definition)
  end

  def user
    @user    = User.find(params[:user_id])
    @entries = MyPersonalDict.
      where(user_id: @user.id).
      order(created_at: :desc)
    render :user
  rescue ActiveRecord::RecordNotFound
    redirect_to users_path, alert: "User not found"
  end


   
end