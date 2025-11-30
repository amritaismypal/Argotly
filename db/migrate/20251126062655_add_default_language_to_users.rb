class AddDefaultLanguageToUsers < ActiveRecord::Migration[8.0]
  def change
    add_column :users, :default_language, :string
  end
end
