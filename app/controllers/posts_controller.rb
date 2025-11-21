class PostsController < ApplicationController
  before_action :require_login, only: [:new, :create, :edit, :update, :destroy]
  before_action :set_post, only: [:show, :edit, :update, :destroy]
  before_action :authorize_user, only: [:edit, :update, :destroy]

  def index
    @posts = Post.all
  end

  def show
    @user = @post.user
  end

  # GET /posts/new
  def new
    @post = Post.new
  end

  # POST /posts
  def create
    @post = current_user.posts.build(post_params)
    
    respond_to do |format|
      if @post.save
        format.html { redirect_to @post, notice: 'Post was successfully created.' }
        format.json { 
          render json: { 
            success: true, 
            post_html: render_to_string(partial: 'posts/post_card', locals: { post: @post }, formats: [:html])
          }
        }
      else
        format.html { render :new, status: :unprocessable_entity }
        format.json { render json: { success: false, error: @post.errors.full_messages.join(', ') }, status: :unprocessable_entity }
      end
    end
  end

  # GET /posts/:id/edit
  def edit
  end

  # PATCH/PUT /posts/:id
  def update
    if @post.update(post_params)
      redirect_to @post, notice: 'Post was successfully updated.'
    else
      render :edit, status: :unprocessable_entity
    end
  end

  # DELETE /posts/:id
  def destroy
    @post.destroy
    redirect_to posts_url, notice: 'Post was successfully deleted.'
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

  private

  def set_post
    @post = Post.find(params[:id])
  end

  def authorize_user
    unless @post.user_id == current_user&.id
      redirect_to posts_path, alert: 'You are not authorized to perform this action.'
    end
  end

  def post_params
    params.require(:post).permit(:content, :language_id)
  end
end