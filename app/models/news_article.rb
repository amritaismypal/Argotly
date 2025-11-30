class NewsArticle < ActiveRecord::Base
  has_many :news_comments
  
  validates :title, presence: true

  scope :search, ->(q) { where('title ILIKE ? OR description ILIKE ?', "%#{q}%", "%#{q}%") if q.present? }
  scope :by_language, ->(lang) { where(language: lang) if lang.present? }
end
