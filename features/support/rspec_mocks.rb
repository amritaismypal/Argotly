require_dependency Rails.root.join('app/services/google_translate_service.rb')
require_dependency Rails.root.join('app/services/news_api/aggregator_service.rb')
require_dependency Rails.root.join('app/services/news_api/guardian_service.rb')
require_dependency Rails.root.join('app/services/news_api/worldnews_service.rb')
require 'rspec/mocks/standalone'

# ============================================================
# Default API Response Stubs
# ============================================================
Before do
  RSpec::Mocks.setup
  
  # Guardian API stubs for news feed
  stub_guardian_api_requests
  
  # WorldNews API stubs for multi-language news
  stub_worldnews_api_requests
  
  # Google Translate API stubs for post translation
  stub_google_translate_requests
end

After do
  begin
    RSpec::Mocks.verify
  ensure
    RSpec::Mocks.teardown
  end
end

# Make RSpec's 'allow', 'receive', etc. methods available in steps
World(RSpec::Mocks::ExampleMethods)

# ============================================================
# Guardian API Stubs
# ============================================================
def stub_guardian_api_requests
  api_key = Rails.application.credentials.dig(:news_api, :guardian_api_key) || 'test-guardian-key'
  
  # Base URL for Guardian API searches
  base_url = 'https://content.guardianapis.com/search'
  
  # Stub default Guardian API response for English news
  guardian_response = {
    response: {
      results: [
        {
          webTitle: 'Breaking News: Tech Innovation',
          webUrl: 'https://example.com/article1',
          webPublicationDate: '2025-12-04T10:00:00Z',
          fields: {
            headline: 'Breaking News: Tech Innovation',
            trailText: 'Latest developments in technology sector',
            bodyText: 'Full article text about technology innovations.'
          }
        },
        {
          webTitle: 'Global Markets Update',
          webUrl: 'https://example.com/article2',
          webPublicationDate: '2025-12-04T09:30:00Z',
          fields: {
            headline: 'Global Markets Update',
            trailText: 'Market indices show steady growth',
            bodyText: 'Detailed market analysis and trends.'
          }
        },
        {
          webTitle: 'Sports: Championship Finals',
          webUrl: 'https://example.com/article3',
          webPublicationDate: '2025-12-04T08:00:00Z',
          fields: {
            headline: 'Sports: Championship Finals',
            trailText: 'Teams compete for top honors',
            bodyText: 'Sports coverage and analysis.'
          }
        }
      ]
    }
  }
  
  # Stub the main feed request (no query, no section)
  stub_request(:get, /#{Regexp.escape(base_url)}.*api-key=#{Regexp.escape(api_key)}.*/).
    to_return(status: 200, body: guardian_response.to_json, headers: { 'Content-Type' => 'application/json' })
end

# ============================================================
# WorldNews API Stubs
# ============================================================
def stub_worldnews_api_requests
  api_key = Rails.application.credentials.dig(:news_api, :worldnews_api_key) || 'test-worldnews-key'
  
  # Base URL for WorldNews API searches
  base_url = 'https://api.worldnewsapi.com/search-news'
  
  # Stub Spanish and French news response
  worldnews_response = {
    news: [
      {
        title: 'España: Nuevas Políticas de Educación',
        url: 'https://example.com/es-article1',
        publish_date: '2025-12-04T10:00:00Z',
        summary: 'El gobierno anuncia reformas educativas importantes',
        text: 'Detailed Spanish news about education policies.',
        language: 'ES',
        source_country: 'ES'
      },
      {
        title: 'France: Initiative Environnementale',
        url: 'https://example.com/fr-article1',
        publish_date: '2025-12-04T09:45:00Z',
        summary: 'La France lance une nouvelle initiative écologique',
        text: 'Detailed French news about environmental initiatives.',
        language: 'FR',
        source_country: 'FR'
      },
      {
        title: 'España: Desarrollo Económico',
        url: 'https://example.com/es-article2',
        publish_date: '2025-12-04T09:15:00Z',
        summary: 'Crecimiento económico en el sector tecnológico',
        text: 'Spanish economic news and analysis.',
        language: 'ES',
        source_country: 'ES'
      },
      {
        title: 'France: Culture et Arts',
        url: 'https://example.com/fr-article2',
        publish_date: '2025-12-04T08:30:00Z',
        summary: 'Découvrez les derniers événements culturels',
        text: 'French cultural news and events.',
        language: 'FR',
        source_country: 'FR'
      }
    ]
  }
  
  # Stub all WorldNews API requests with default response
  stub_request(:get, /#{Regexp.escape(base_url)}.*api-key=#{Regexp.escape(api_key)}.*/).
    to_return(status: 200, body: worldnews_response.to_json, headers: { 'Content-Type' => 'application/json' })
end

# ============================================================
# Google Translate API Stubs
# ============================================================
def stub_google_translate_requests
  # Define translation mappings for specific test phrases
  translation_map = {
    'chismosa' => { 'EN' => 'gossip', 'ES' => 'chismosa', 'FR' => 'commère' },
    'bouffer' => { 'EN' => 'to eat', 'ES' => 'comer', 'FR' => 'bouffer' },
    'Hello from Alice' => { 'EN' => 'Hello from Alice', 'ES' => 'Hola de Alice', 'FR' => 'Bonjour d\'Alice' },
    'Voici &amp; du texte &lt;important&gt;' => { 'EN' => 'Here & important text', 'ES' => 'Aquí y texto importante', 'FR' => 'Voici & texte important' },
  }
  
  # Mock the GoogleTranslateService.translate class method
  allow(GoogleTranslateService).to receive(:translate) do |text, target_language|
    clean_text = text.to_s.strip
    
    # Check if we have a direct mapping for this text
    if translation_map[clean_text]
      translated = translation_map[clean_text][target_language]
      if translated
        translated
      else
        raise StandardError.new("Translation failed: Unsupported target language #{target_language}")
      end
    else
      # For unmapped text, generate a simple translation
      # This allows tests with new content to still pass
      case target_language
      when 'EN'
        "#{clean_text} (translated to English)"
      when 'ES'
        "#{clean_text} (traducido al español)"
      when 'FR'
        "#{clean_text} (traduit en français)"
      else
        raise StandardError.new("Translation failed: Unsupported target language #{target_language}")
      end
    end
  end
end

# ============================================================
# Test Helper Methods
# ============================================================

# Override a specific Guardian API response for a scenario
def stub_guardian_api_with_custom_response(response_body)
  api_key = Rails.application.credentials.dig(:news_api, :guardian_api_key) || 'test-guardian-key'
  base_url = 'https://content.guardianapis.com/search'
  
  stub_request(:get, /#{Regexp.escape(base_url)}.*api-key=#{Regexp.escape(api_key)}.*/).
    to_return(status: 200, body: response_body.to_json, headers: { 'Content-Type' => 'application/json' })
end

# Override a specific WorldNews API response for a scenario
def stub_worldnews_api_with_custom_response(response_body)
  api_key = Rails.application.credentials.dig(:news_api, :worldnews_api_key) || 'test-worldnews-key'
  base_url = 'https://api.worldnewsapi.com/search-news'
  
  stub_request(:get, /#{Regexp.escape(base_url)}.*api-key=#{Regexp.escape(api_key)}.*/).
    to_return(status: 200, body: response_body.to_json, headers: { 'Content-Type' => 'application/json' })
end

# Stub API error response
def stub_guardian_api_with_error
  api_key = Rails.application.credentials.dig(:news_api, :guardian_api_key) || 'test-guardian-key'
  base_url = 'https://content.guardianapis.com/search'
  
  stub_request(:get, /#{Regexp.escape(base_url)}.*api-key=#{Regexp.escape(api_key)}.*/).
    to_return(status: 500, body: { error: 'Internal Server Error' }.to_json, headers: { 'Content-Type' => 'application/json' })
end

def stub_worldnews_api_with_error
  api_key = Rails.application.credentials.dig(:news_api, :worldnews_api_key) || 'test-worldnews-key'
  base_url = 'https://api.worldnewsapi.com/search-news'
  
  stub_request(:get, /#{Regexp.escape(base_url)}.*api-key=#{Regexp.escape(api_key)}.*/).
    to_return(status: 500, body: { error: 'Internal Server Error' }.to_json, headers: { 'Content-Type' => 'application/json' })
end