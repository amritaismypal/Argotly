class LangTranslationsController < ApplicationController
  def translate
    begin
      @post = Post.find(params[:post_id])
    rescue ActiveRecord::RecordNotFound
      render json: { success: false, error: 'Post not found' }, status: :not_found
      return
    end

    original_post = @post.content

    lang_map = {
      "English" => "EN",
      "Spanish" => "ES",
      "French"  => "FR"
    }
    target_language = lang_map[current_user.default_language]

    begin
      translated_text = GoogleTranslateService.translate(original_post, target_language)
      render json: { success: true, translated_text: translated_text }
    rescue => e
      render json: { success: false, error: e.message }, status: :unprocessable_entity
    end
  end
end