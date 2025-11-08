class TranslationsController < ApplicationController
  def translate
    user = User.find(params[:id])
    target_language = params[:target_language]
    
    service = GoogleTranslateService.new
    text_to_translate = user.bio.presence || "#{user.name} — Lorem ipsum dolor sit amet, consectetur adipiscing elit."
    translated_text = service.translate(text_to_translate, target_language)
    
    if translated_text
      render json: { success: true, translation: translated_text }
    else
      render json: { success: false, error: 'Translation failed' }, status: :unprocessable_entity
    end
  end
end