class CreateDebateParticipants < ActiveRecord::Migration[8.1]
  def change
    create_table :debate_participants, id: :uuid do |t|
      t.references :debate, null: false, foreign_key: true, type: :uuid
      t.references :user, null: false, foreign_key: true, type: :uuid

      t.timestamps
    end

    add_index :debate_participants, [ :debate_id, :user_id ], unique: true
  end
end
