class CreateNotifications < ActiveRecord::Migration[8.1]
  def change
    create_table :notifications, id: :uuid do |t|
      # Associations
      t.uuid :user_id, null: false, default: ""
      t.uuid :triggered_by_id

      # Polymorphic association
      t.uuid :notifiable_id
      t.string :notifiable_type

      # Core fields
      t.string :category, null: false
      t.text :message, null: false
      t.integer :priority, default: 0

      # Read status
      t.datetime :read_at

      # Metadata
      t.jsonb :metadata, default: {}

      t.timestamps
    end

    # Indexes
    add_index :notifications, :user_id
    add_index :notifications, [ :user_id, :read_at ]
    add_index :notifications, [ :user_id, :category ]
    add_index :notifications, [ :notifiable_id, :notifiable_type ]
    add_index :notifications, [ :user_id, :notifiable_id, :notifiable_type ], name: "idx_notifications_on_user_and_notifiable"
    add_index :notifications, :created_at

    # Foreign keys
    add_foreign_key :notifications, :users
    add_foreign_key :notifications, :users, column: :triggered_by_id
  end
end
