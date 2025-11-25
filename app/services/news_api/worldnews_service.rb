class NewsApi::WorldnewsService
  BASE = 'https://api.worldnewsapi.com'

  def initialize(api_key: Rails.application.credentials.dig(:news_api, :worldnews_api_key))
    @api_key = api_key
  end

  def top_articles(country: nil, page_size: 10)
    params = {
      "api-key": @api_key,
      number: page_size
    }
    # Accept comma-separated countries for multi-country fetch
    params[:"source-countries"] = country if country

    uri = URI("#{BASE}/search-news")
    uri.query = URI.encode_www_form(params)

    Rails.logger.info("WorldNews API: requesting #{uri}")

    http = Net::HTTP.new(uri.host, uri.port)
    http.use_ssl = true
    http.open_timeout = 5
    http.read_timeout = 8

    res = http.get(uri.request_uri)
    return [] unless res.is_a?(Net::HTTPSuccess)

    body = JSON.parse(res.body || '{}')
    articles = body["news"] || []

    require 'cgi'
    articles.map do |a|
      # Try to extract a good description for the popup
      desc = a["summary"]
      if desc.blank? && a["text"]
        desc = a["text"].split(/\n|\r|\r\n/).find { |p| p.strip.length > 40 } || a["text"].split(/\n|\r|\r\n/).first
      end
      # Unescape HTML entities and normalize unicode
      clean_title = CGI.unescapeHTML(a["title"] || "").gsub(/[\u2018\u2019\u201A\u201B\u2032\u2035]/, "'").gsub(/[\u201C\u201D\u201E\u201F]/, '"')
      clean_desc = CGI.unescapeHTML(desc || "").gsub(/[\u2018\u2019\u201A\u201B\u2032\u2035]/, "'").gsub(/[\u201C\u201D\u201E\u201F]/, '"')
      {
        title: clean_title,
        description: clean_desc,
        url: a["url"],
        language: a["language"]&.upcase || 'EN',
        source_country: a["source_country"]&.upcase,
        source: "worldnews",
        published_at: a["publish_date"] && Time.parse(a["publish_date"])
      }
    end
  rescue => e
    Rails.logger.error("WorldNews API error: #{e.class} #{e.message}")
    []
  end
end
