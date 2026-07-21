class CreateFinalVotes < ActiveRecord::Migration[8.1]
  def change
    create_table :final_votes, id: :uuid do |t|
      t.references :user, null: false, default: "", foreign_key: true, type: :uuid
      t.references :claim, null: false, default: "", foreign_key: true, type: :uuid
      t.integer :score, null: false, default: 0

      t.timestamps
    end

    add_index :final_votes, [ :user_id, :claim_id ], unique: true
  end
end
