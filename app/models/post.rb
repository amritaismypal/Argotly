# app/models/post.rb
class Post < ActiveRecord::Base
    belongs_to :user
    belongs_to :language

    validates :user, presence: true
    validates :content, presence: true
end