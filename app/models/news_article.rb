class NewsArticle < ActiveRecord::Base
  has_many :news_comments
  
  validates :title, presence: true

  scope :search, ->(q) { where('LOWER(title) LIKE ? OR LOWER(description) LIKE ?', "%#{q.downcase}%", "%#{q.downcase}%") if q.present? }
  scope :by_language, ->(lang) { where(language: lang) if lang.present? }
end
