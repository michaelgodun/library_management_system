class CreateBooks < ActiveRecord::Migration[8.1]
  def change
    create_table :books do |t|
      t.integer :serial_number, null: false, index: { unique: true }
      t.string :title, null: false
      t.string :author, null: false
      t.datetime :borrowed_at
      t.references :user, foreign_key: true, null: true

      t.timestamps
    end
  end
end
