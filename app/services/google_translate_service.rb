require 'google/cloud/translate'

class GoogleTranslateService
  def self.translate(text, target_language)
    # Initialize the Google Cloud Translate client
    translate = Google::Cloud::Translate.translation_service do |config|
      config.credentials = JSON.parse(Rails.application.credentials.dig(:google, :translation_key_json))
    end

    # Set up the request
    project_id = Rails.application.credentials.dig(:google, :translation_project_id)
    location_id = "global"
    parent = "projects/#{project_id}/locations/#{location_id}"

    # Make the translation request
    response = translate.translate_text(
      contents: [text],
      target_language_code: target_language,
      parent: parent
    )

  # Return the translated text, normalized for apostrophes and quotes
  # text = response.translations.first.translated_text
  # text.gsub(/[\u2018\u2019\u201A\u201B\u2032\u2035]/, "'").gsub(/[\u201C\u201D\u201E\u201F]/, '"')
  translated_text = response.translations&.first&.translated_text

  if translated_text
    # Return the translated text, normalized for apostrophes and quotes
    # Assign the result of the cleaning to a variable for clarity and return it
    cleaned_text = translated_text
      .gsub(/[\u2018\u2019\u201A\u201B\u2032\u2035]/, "'") # Replace various smart quotes/apostrophes with standard ASCII '
      .gsub(/[\u201C\u201D\u201E\u201F]/, '"')   # Replace various smart quotes with standard ASCII "
      
    return cleaned_text
  else
    raise "Translation response was empty."
  end

  rescue => e
    Rails.logger.error "Translation error: #{e.message}"
    raise "Translation failed: #{e.message}"
  end
end