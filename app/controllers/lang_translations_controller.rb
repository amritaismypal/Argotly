class LangTranslationsController < ApplicationController
  def translate
    begin
      @post = Post.find(params[:post_id])
    rescue ActiveRecord::RecordNotFound
      render json: { success: false, error: 'Post not found' }, status: :not_found
      return
    end

    original_post = CGI.unescapeHTML(@post.content)

    user_default_language = current_user.default_language
    post_language_name = @post.language&.name

    # If post is in user's default language, return available languages
    if post_language_name == user_default_language
      # Get all languages except the default one
      available_languages = Language.where.not(name: user_default_language).order(:name)
      render json: {
        success: true,
        is_default_language: true,
        available_languages: available_languages.map { |l| { name: l.name, code: l.code } }
      }
      return
    end

    # Post is NOT in user's default language, translate to default language
    target_language_code = lang_map[user_default_language]

    begin
      translated_text = GoogleTranslateService.translate(original_post, target_language_code)
      translated_text = CGI.unescapeHTML(translated_text)
      render json: { success: true, translated_text: translated_text, is_default_language: false }
    rescue => e
      render json: { success: false, error: e.message }, status: :unprocessable_entity
    end
  end

  def translate_to_target
    begin
      @post = Post.find(params[:post_id])
    rescue ActiveRecord::RecordNotFound
      render json: { success: false, error: 'Post not found' }, status: :not_found
      return
    end

    target_language_name = params[:target_language]
  

    target_language_code = lang_map[target_language_name]

    unless target_language_code
      render json: { success: false, error: 'Invalid target language' }, status: :bad_request
      return
    end

    original_post = @post.content

    begin
      translated_text = GoogleTranslateService.translate(original_post, target_language_code)
      translated_text = CGI.unescapeHTML(translated_text)
      render json: { success: true, translated_text: translated_text }
    rescue => e
      render json: { success: false, error: e.message }, status: :unprocessable_entity
    end
  end

  private

  def lang_map = {
      "English" => "EN",
      "Spanish" => "ES",
      "French"  => "FR"
    }
end