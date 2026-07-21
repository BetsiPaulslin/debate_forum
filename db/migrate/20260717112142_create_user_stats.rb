# db/migrate/xxxxx_create_user_stats.rb

class CreateUserStats < ActiveRecord::Migration[8.1]
  def change
    create_table :user_stats, id: :uuid do |t|
      t.uuid :user_id, null: false
      t.integer :reputation, default: 0
      t.integer :rank, default: 0
      t.integer :claims_count, default: 0
      t.integer :wins_count, default: 0
      t.float :avg_rating, default: 0.0
      t.integer :debates_count, default: 0
      t.integer :debates_participated, default: 0
      t.integer :community_favorites, default: 0
      t.integer :accepted_rebuttals, default: 0
      t.integer :moderator_highlights, default: 0
      t.string :preferred_stance
      t.string :strongest_category
      t.jsonb :awards, default: {}
      t.jsonb :frequently_debated_topics, default: {}
      t.datetime :last_calculated_at
      t.timestamps
    end

    add_index :user_stats, :user_id, unique: true
    add_index :user_stats, :reputation
    add_foreign_key :user_stats, :users
  end
end
