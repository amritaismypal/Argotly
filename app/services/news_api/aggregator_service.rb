class NewsApi::AggregatorService
  def initialize(
    guardian_key: Rails.application.credentials.dig(:news_api, :guardian_api_key), 
    worldnews_key: Rails.application.credentials.dig(:news_api, :worldnews_api_key)
  )
    @guardian = NewsApi::GuardianService.new(api_key: guardian_key)
    @worldnews = NewsApi::WorldnewsService.new(api_key: worldnews_key)
  end

  # returns up to count articles grouped by language
  def fetch_top_by_language(count_per_lang: 3, query: nil)
    en = @guardian.top_articles(q: query, page_size: count_per_lang)
    # Single WorldNews API request for both ES and FR
    world_articles = @worldnews.top_articles(country: 'ES,FR', page_size: count_per_lang * 4)

    # Split results by language
    es_articles = world_articles.select { |a| a[:language] == 'ES' || a[:language] == 'SPANISH' || a[:source_country] == 'ES' }
    fr_articles = world_articles.select { |a| a[:language] == 'FR' || a[:language] == 'FRENCH' || a[:source_country] == 'FR' }

    # If not enough French, try to fetch more with a second API call
    if fr_articles.size < count_per_lang
      more_fr = @worldnews.top_articles(country: 'FR', page_size: count_per_lang * 2)
      fr_articles += more_fr.select { |a| a[:language] == 'FR' || a[:language] == 'FRENCH' || a[:source_country] == 'FR' }
    end
    # If not enough Spanish, try to fetch more with a second API call
    if es_articles.size < count_per_lang
      more_es = @worldnews.top_articles(country: 'ES', page_size: count_per_lang * 2)
      es_articles += more_es.select { |a| a[:language] == 'ES' || a[:language] == 'SPANISH' || a[:source_country] == 'ES' }
    end

    es = es_articles.first(count_per_lang)
    fr = fr_articles.first(count_per_lang)

    result = {
      'EN' => en.first(count_per_lang),
      'ES' => es,
      'FR' => fr
    }

    # Persist into DB for daily usage (create or update by url)
    result.each do |lang, articles|
      next unless articles
      articles.each do |a|
        begin
          next unless a[:title] && a[:url]
          na = NewsArticle.find_or_initialize_by(url: a[:url])
          na.title = a[:title]
          na.description = a[:description]
          na.language = lang
          na.source = a[:source]
          na.published_at = a[:published_at]
          na.save!
        rescue => e
          Rails.logger.error("Failed to save news article: #{e.class} #{e.message}")
        end
      end
    end

    # Return only 3 per language (prefer DB-stored versions for stability)
    final = {}
    ['EN','ES','FR'].each do |l|
      final[l] = NewsArticle.where(language: l).order(published_at: :desc).limit(count_per_lang).map do |na|
        { title: na.title, description: na.description, url: na.url, language: na.language, source: na.source, published_at: na.published_at }
      end
    end

    final
  end
end
