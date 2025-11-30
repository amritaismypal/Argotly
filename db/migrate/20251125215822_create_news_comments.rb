class CreateNewsComments < ActiveRecord::Migration[6.0] 
  def change 
    create_table :news_comments do |t| 
      t.references :news_article, null: false, foreign_key: true 
      t.references :user, null: false, foreign_key: true 
      t.text :content
      t.integer :parent_id, index: true 
      t.datetime :deleted_at, index: true
      t.timestamps 
    end   
    add_foreign_key :news_comments, :news_comments, column: :parent_id 
  end 
end