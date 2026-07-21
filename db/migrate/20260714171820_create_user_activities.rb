class CreateUserActivities < ActiveRecord::Migration[8.1]
  def change
    create_table :user_activities, id: :uuid do |t|
      t.uuid :user_id, null: false
      t.string :activity_type, null: false
      t.uuid :source_id
      t.string :source_type
      t.string :title, null: false
      t.string :subtitle
      t.text :preview
      t.jsonb :metadata, default: {}
      t.timestamps
    end

    # Indexes
    add_index :user_activities, :user_id
    add_index :user_activities, [ :user_id, :created_at ]
    add_index :user_activities, [ :source_id, :source_type ]
    add_index :user_activities, :activity_type
    add_index :user_activities, :created_at

    # Foreign key
    add_foreign_key :user_activities, :users
  end
end
