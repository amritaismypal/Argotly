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
        format.html { redirect_to profile_path, notice: 'Post was successfully created.' }
        format.json { 
          render json: { 
            success: true, 
            post_html: render_to_string(partial: 'posts/post_card', locals: { post: @post, show_controls: true }, formats: [:html])
          }
        }
      else
        format.html { redirect_to profile_path, alert: @post.errors.full_messages.join(', ') }
        format.json { render json: { success: false, error: @post.errors.full_messages.join(', ') }, status: :unprocessable_entity }
      end
    end
  end

  # GET /posts/:id/edit
  def edit
  end

  # PATCH/PUT /posts/:id
  def update
    respond_to do |format|
      if @post.update(post_params)
        format.html { redirect_to profile_path, notice: 'Post was successfully updated.' }
        format.json { 
          render json: { 
            success: true, 
            content: @post.content,
            language_id: @post.language_id
          }
        }
      else
        format.html { redirect_to profile_path, alert: @post.errors.full_messages.join(', ') }
        format.json { render json: { success: false, error: @post.errors.full_messages.join(', ') }, status: :unprocessable_entity }
      end
    end
  end

  # DELETE /posts/:id
  def destroy
    @post.destroy
    
    respond_to do |format|
      format.html { redirect_to profile_path, notice: 'Post was successfully deleted.' }
      format.json { render json: { success: true, message: 'Post was successfully deleted.' } }
    end
  end

  #new for argotly (feed)
  def feed
    @posts = Post.includes(:user, :language)
               .search(params[:query])
               .by_language(params[:languages])
               .order(created_at: :desc)
    # Determine whether to refresh news from APIs:
    # - Refresh if news DB is empty
    # - Refresh if latest refresh is older than 24 hours
    last_article_time = NewsArticle.order(updated_at: :desc).limit(1).pluck(:updated_at).first
    need_refresh = last_article_time.nil? || last_article_time < 24.hours.ago

    if need_refresh
      Rails.logger.info("News feed: refreshing articles (need_refresh=#{need_refresh})")
      # Do NOT delete existing articles. AggregatorService will upsert by URL so
      # historical articles remain in the DB. Run the aggregator to fetch and
      # persist any new articles.
      aggregator = NewsApi::AggregatorService.new
      begin
        aggregator.fetch_top_by_language(count_per_lang: 3)
      rescue => e
        Rails.logger.error("News aggregator error: #{e.class} #{e.message}")
      end
    end

    # Load news from DB (filter by query if provided)
    # Load ALL articles to preserve comment history, ordered by published_at descending
    @news_articles = NewsArticle.all
    if params[:news_query].present?
      q = "%#{params[:news_query].downcase}%"
      @news_articles = @news_articles.where('LOWER(title) LIKE ? OR LOWER(description) LIKE ?', q, q)
    end
    if params[:languages].present?
      @news_articles = @news_articles.where(language: params[:languages])
    end
    @news_articles = @news_articles.order(published_at: :desc).includes(:news_comments)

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
  rescue ActiveRecord::RecordNotFound
    respond_to do |format|
      format.html { redirect_to posts_path, alert: 'Post not found.' }
      format.json { render json: { success: false, error: 'Post not found.' }, status: :not_found }
    end
  end

  def authorize_user
    unless @post.user_id == current_user&.id
      respond_to do |format|
        format.html { redirect_to posts_path, alert: 'You are not authorized to perform this action.' }
        format.json { render json: { success: false, error: 'You are not authorized to perform this action.' }, status: :forbidden }
      end
      return false
    end
  end

  def post_params
    params.require(:post).permit(:content, :language_id)
  end
end