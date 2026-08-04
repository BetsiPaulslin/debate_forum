class AddModerationFieldsToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :suspended_until, :datetime
    add_column :users, :banned, :boolean, default: false
    add_column :users, :previous_reports_count, :integer, default: 0
  end
end
