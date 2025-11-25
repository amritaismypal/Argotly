# app/models/post.rb
class Post < ActiveRecord::Base
    MAX_CONTENT_LENGTH = 280
    belongs_to :user
    belongs_to :language

    validates :user, presence: true
    validates :content, presence: true, length: { maximum: MAX_CONTENT_LENGTH}

    scope :search, ->(query) {
        if query.present?
            where("LOWER(content) LIKE ?", "%#{query.downcase}%")
        else
            all
        end
    }

    scope :by_language, ->(lang_code) {
        if lang_code.present?
            joins(:language).where(languages: { code: lang_code })
        else
            all
        end
    }
end