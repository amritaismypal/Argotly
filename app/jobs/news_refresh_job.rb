class NewsRefreshJob < ApplicationJob
  queue_as :default

  def perform(*args)
    aggregator = NewsApi::AggregatorService.new
    aggregator.fetch_top_by_language(count_per_lang: 3)
  rescue => e
    Rails.logger.error("NewsRefreshJob failed: #{e.class} #{e.message}")
  end
end
