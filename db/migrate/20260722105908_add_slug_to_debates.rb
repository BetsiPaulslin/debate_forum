class AddSlugToDebates < ActiveRecord::Migration[8.1]
  def change
    add_column :debates, :slug, :string
    add_index :debates, :slug, unique: true
  end
end
