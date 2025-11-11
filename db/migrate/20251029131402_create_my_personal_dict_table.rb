class CreateMyPersonalDictTable < ActiveRecord::Migration[5.2]
  def change
    create_table :my_personal_dicts do |t|
      t.references :user, null: false
      t.references :language, null: false
      t.string :word
      t.text :definition
      t.timestamps
    end
    add_foreign_key :my_personal_dicts, :users, column: :user_id
    add_foreign_key :my_personal_dicts, :languages, column: :language_id
    add_index :my_personal_dicts, [:user_id, :language_id]
    add_index :my_personal_dicts, [:user_id, :language_id, :word], unique: true
  end
end
