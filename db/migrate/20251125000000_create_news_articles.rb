class CreateNewsArticles < ActiveRecord::Migration[6.0]
  def change
    create_table :news_articles do |t|
      t.string :title, null: false
      t.text :description
      t.string :url
      t.string :language, index: true
      t.string :source
      t.datetime :published_at

      t.timestamps
    end
  end
end
