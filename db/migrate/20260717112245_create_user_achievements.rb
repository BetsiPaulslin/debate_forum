class CreateUserAchievements < ActiveRecord::Migration[8.1]
  def change
    create_table :user_achievements, id: :uuid do |t|
      t.uuid :user_id, null: false
      t.string :name, null: false
      t.string :category, null: false  # winning_argument, community_favorite, etc.
      t.text :description
      t.jsonb :metadata, default: {}
      t.datetime :unlocked_at, null: false
      t.timestamps
    end

    add_index :user_achievements, :user_id
    add_index :user_achievements, [ :user_id, :category ]
    add_foreign_key :user_achievements, :users
  end
end
