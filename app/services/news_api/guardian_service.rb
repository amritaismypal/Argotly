require 'net/http'
require 'uri'
require 'json'

class NewsApi::GuardianService
  BASE = 'https://content.guardianapis.com'

  def initialize(api_key: Rails.application.credentials.dig(:news_api, :guardian_api_key))
    @api_key = api_key
  end

  # returns array of hashes: { title, description, url, language, source, published_at }
  def top_articles(q: nil, page_size: 10, section: nil)
    params = {
      'api-key' => @api_key,
      'page-size' => page_size,
      'show-fields' => 'bodyText,headline,trailText'
    }
    params['q'] = q if q
    params['section'] = section if section

    uri = URI(BASE + '/search')
    uri.query = URI.encode_www_form(params)

    Rails.logger.info("Guardian API: requesting #{uri}")

    http = Net::HTTP.new(uri.host, uri.port)
      http.use_ssl = (uri.scheme == 'https')
      http.open_timeout = 5
      http.read_timeout = 8

      res = http.get(uri.request_uri)
      return [] unless res.is_a?(Net::HTTPSuccess)

      body = JSON.parse(res.body || '{}')
      results = body.dig('response', 'results') || []
  
    results.map do |r|
      {
        title: r.dig('fields', 'headline') || r['webTitle'],
        description: r.dig('fields', 'trailText') || r.dig('fields', 'bodyText')&.split("\n")&.first,
        url: r['webUrl'],
        language: 'EN',
        source: 'guardian',
        # Use Time.zone.parse for better Rails integration and timezone handling
        published_at: r['webPublicationDate'] && Time.zone.parse(r['webPublicationDate']) 
      }
    end
  rescue => e
    Rails.logger.error("Guardian API error: #{e.class} #{e.message}")
    []
  end
end