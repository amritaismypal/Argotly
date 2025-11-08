class LangTranslationsController < ApplicationController
  def translate
    text = params[:text]
    target_language = params[:target_language]
    
    begin
      translated_text = GoogleTranslateService.translate(text, target_language)
      render json: { success: true, translated_text: translated_text }
    rescue => e
      render json: { success: false, error: e.message }, status: :unprocessable_entity
    end
  end
end