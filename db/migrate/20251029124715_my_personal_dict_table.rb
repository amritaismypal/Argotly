class MyPersonalDictTable < ActiveRecord::Migration[5.2]
  def change
    create_table :my_personal_dicts do |t|
      t.integer :user_id, null: false
      t.string :language, null: false
      t.string :word, null: false
      t.text :definition, null: false
      t.timestamps
    end
    add_foreign_key :my_personal_dicts, :users, column: :user_id
    add_index :my_personal_dicts, [:user_id, :language]
    add_index :my_personal_dicts, [:user_id, :language, :word], unique: true
  end
end
