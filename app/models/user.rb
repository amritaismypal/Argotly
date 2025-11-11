# app/models/user.rb
class User < ActiveRecord::Base
<<<<<<< HEAD
    has_many :posts
    has_many :my_personal_dicts
=======
<<<<<<< HEAD
    scope :search, ->(query) {
        if query.present?
            where("LOWER(name) LIKE :q ", q: "%#{query.downcase}%")
        else
            all
        end
    }
=======
    has_many :posts
    has_many :my_personal_dicts
>>>>>>> 3c4f450 (Set up Posts DB and logic -> currently there is a timezone issue where the dates of posts are showing one day after when they were actually created)
>>>>>>> 5ed2fb0 (Set up Posts DB and logic -> currently there is a timezone issue where the dates of posts are showing one day after when they were actually created)
end