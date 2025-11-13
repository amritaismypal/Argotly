# app/models/user.rb
class User < ActiveRecord::Base

    has_many :posts
    has_many :my_personal_dicts

end