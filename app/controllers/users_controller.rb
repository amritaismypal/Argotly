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
    if params[:languages].present?
      @posts = @user.posts
                    .joins(:language)
                    .where(languages: { code: params[:languages] })
                    .order(created_at: :desc)
    else
      @posts = @user.posts.order(created_at: :desc)
    end
    @available_language_codes = Post.where(user_id: @user.id)
                                 .joins(:language)
                                 .distinct
                                 .pluck('languages.code')
    @dictionaries = @user.my_personal_dicts.order(created_at: :desc)
  end
  
  #new for argotly (personal posts)
  def personal_posts
    @users = User.all.order(created_at: :desc)
    render :index
  end

  # def create
  #   @post = current_user.posts.build(post_params)

  #   respond_to do |format|
  #     if @post.save
  #       post_html = render_to_string(
  #         partial: 'posts/post_card',
  #         locals: { post: @post, show_controls: true }
  #       )

  #       # Ensure we pass language info
  #       language = @post.language

  #       format.json do
  #         render json: {
  #           success: true,
  #           post_html: post_html,
  #           language_code: language&.code,
  #           language_name: language&.name
  #         }
  #       end

  #       format.html { redirect_to profile_path, notice: 'Post created.' }
  #     else
  #       format.json do
  #         render json: { success: false, error: @post.errors.full_messages.to_sentence }, status: :unprocessable_entity
  #       end

  #       format.html { render :new }
  #     end
  #   end
  # end

  def update
    @user = current_user
    if @user.update(user_params)
      respond_to do |format|
        format.html { redirect_to profile_path, notice: 'Language updated!' }
        format.json { render json: { success: true } }
      end
    else
      respond_to do |format|
        format.html { render :edit }
        format.json { render json: { success: false, errors: @user.errors.full_messages }, status: :unprocessable_entity }
      end
    end
  end

  private

  def user_params
    params.require(:user).permit(:default_language)
  end
end