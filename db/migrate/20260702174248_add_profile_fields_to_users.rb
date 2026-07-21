class AddProfileFieldsToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :first_name, :string, default: "", null: false
    add_column :users, :last_name, :string
    add_column :users, :username, :string, default: "", null: false
    add_column :users, :biography, :text
    add_column :users, :contribution_philosophy, :text
    add_column :users, :interests, :text, array: true, default: [], null: false
    add_column :users, :tags, :text, array: true, default: [], null: false
    add_column :users, :notification_preferences, :jsonb, default: {}
    add_column :users, :admin, :boolean, default: false, null: false
    add_column :users, :active, :boolean, default: true, null: false
  end
end
