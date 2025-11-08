require 'google/cloud/translate'

class GoogleTranslateService
  def self.translate(text, target_language)
    # Initialize the Google Cloud Translate client
    translate = Google::Cloud::Translate.translation_service do |config|
<<<<<<< HEAD
      config.credentials = JSON.parse(Rails.application.credentials.dig(:google, :translation_key_json))
    end

    # Set up the request
    project_id = Rails.application.credentials.dig(:google, :translation_project_id)
=======
      config.credentials = JSON.parse(ENV['GOOGLE_TRANSLATE_CREDENTIALS'])
    end

    # Set up the request
    project_id = ENV['GOOGLE_CLOUD_PROJECT']
>>>>>>> 9f12185 (Basic template for google translate api call)
    location_id = "global"
    parent = "projects/#{project_id}/locations/#{location_id}"

    # Make the translation request
    response = translate.translate_text(
      contents: [text],
      target_language_code: target_language,
      parent: parent
    )

    # Return the translated text
    response.translations.first.translated_text
  rescue => e
    Rails.logger.error "Translation error: #{e.message}"
    raise "Translation failed: #{e.message}"
  end
end