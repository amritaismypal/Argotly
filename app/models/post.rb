class Psot < ActiveRecord::Base
    self.table_name = "posts"
    belongs_to :user
end