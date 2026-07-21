class CreateReplies < ActiveRecord::Migration[8.1]
  def change
    create_table :replies, id: :uuid do |t|
      t.uuid :claim_id, null: false  # The claim this reply belongs to
      t.uuid :user_id, null: false   # Who wrote the reply
      t.uuid :parent_id              # For nested replies (reply to a reply)
      t.text :body, null: false
      t.string :stance               # Pro/Con (optional for replies)
      t.integer :vote_value, default: 0
      t.timestamps
    end

    add_index :replies, :claim_id
    add_index :replies, :user_id
    add_index :replies, :parent_id
    add_index :replies, [ :claim_id, :created_at ]

    add_foreign_key :replies, :claims
    add_foreign_key :replies, :users
    add_foreign_key :replies, :replies, column: :parent_id
  end
end
