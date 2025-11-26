namespace :news do
  desc 'Refresh news articles now (used by cron or scheduler)'
  task refresh: :environment do
    Rails.logger.info 'Refreshing news articles'
    NewsRefreshJob.perform_now
  end
end
