class NewsComment < ActiveRecord::Base
  belongs_to :news_article
  belongs_to :user
  belongs_to :parent, class_name: 'NewsComment', optional: true
  has_many :replies, class_name: 'NewsComment', foreign_key: 'parent_id', dependent: :nullify

  validates :content, presence: true, if: :not_deleted?

  def soft_delete
    update(deleted_at: Time.current, content: nil)
  end

  def deleted?
    deleted_at.present?
  end

  def not_deleted?
    !deleted?
  end
end
