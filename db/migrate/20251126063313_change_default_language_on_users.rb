class ChangeDefaultLanguageOnUsers < ActiveRecord::Migration[8.0]
  def change
    change_column_default :users, :default_language, "English"
    change_column_null :users, :default_language, false, "English"
  end
end
