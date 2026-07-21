class CreateDiscussionVotes < ActiveRecord::Migration[8.1]
  def change
    create_table :discussion_votes, id: :uuid do |t|
      t.references :user, null: false, default: "", foreign_key: true, type: :uuid
      t.references :claim, null: false, default: "", foreign_key: true, type: :uuid
      t.integer :vote_value, null: false, default: ""

      t.timestamps
    end

    add_index :discussion_votes, [ :user_id, :claim_id ], unique: true
  end
end
