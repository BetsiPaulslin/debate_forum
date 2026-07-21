# db/migrate/xxxxx_create_moderation_reports.rb

class CreateModerationReports < ActiveRecord::Migration[8.1]
  def change
    create_table :moderation_reports, id: :uuid do |t|
      t.uuid :reporter_id, null: false
      t.uuid :moderator_id
      t.uuid :reported_user_id, null: false

      t.string :reportable_type, null: false
      t.uuid :reportable_id, null: false

      t.string :reason, null: false
      t.text :details

      t.float :ai_confidence_score
      t.string :ai_detected_reason
      t.string :ai_suggested_action
      t.float :ai_confidence_action

      t.string :status, null: false, default: "pending"
      t.string :action_taken
      t.text :resolution_notes

      t.datetime :resolved_at
      t.boolean :notified_reporter, default: false
      t.boolean :notified_reported_user, default: false

      t.timestamps
    end

    add_index :moderation_reports, :reporter_id
    add_index :moderation_reports, :moderator_id
    add_index :moderation_reports, :reported_user_id
    add_index :moderation_reports, [ :reportable_type, :reportable_id ], name: "idx_moderation_reports_on_reportable"
    add_index :moderation_reports, :status
    add_index :moderation_reports, :created_at

    add_foreign_key :moderation_reports, :users, column: :reporter_id
    add_foreign_key :moderation_reports, :users, column: :moderator_id
    add_foreign_key :moderation_reports, :users, column: :reported_user_id
  end
end
