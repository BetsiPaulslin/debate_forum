# db/migrate/xxxxx_create_debates.rb
class CreateDebates < ActiveRecord::Migration[8.1]
  def change
    create_table :debates, id: :uuid do |t|
      t.string :title, null: false
      t.text :description, null: false
      t.string :phase, default: "upcoming", null: false
      t.datetime :starts_at, null: false
      t.integer :discussion_duration, default: 48, null: false
      t.integer :voting_duration, default: 72, null: false
      t.text :verdict
      t.references :category, null: false, foreign_key: true, type: :uuid
      t.references :created_by, null: false, foreign_key: { to_table: :users }, type: :uuid

      t.timestamps
    end

    add_index :debates, :phase
    add_index :debates, :starts_at
  end
end
