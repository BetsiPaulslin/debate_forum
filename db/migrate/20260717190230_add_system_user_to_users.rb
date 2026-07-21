class AddSystemUserToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :system_user, :boolean, default: false
    add_index :users, :system_user
  end
end
