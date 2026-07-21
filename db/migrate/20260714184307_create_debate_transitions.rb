class CreateDebateTransitions < ActiveRecord::Migration[8.1]
  def change
    create_table :debate_transitions, id: :uuid do |t|
      t.uuid :debate_id, null: false
      t.uuid :actor_id
      t.string :event_type, null: false
      t.string :title, null: false
      t.string :subtitle
      t.text :preview
      t.string :badge_label
      t.jsonb :metadata, default: {}
      t.timestamps
    end

    add_index :debate_transitions, :debate_id
    add_index :debate_transitions, :actor_id
    add_index :debate_transitions, [ :debate_id, :created_at ]
    add_index :debate_transitions, :event_type
    add_index :debate_transitions, :created_at

    add_foreign_key :debate_transitions, :debates
    add_foreign_key :debate_transitions, :users, column: :actor_id
  end
end
