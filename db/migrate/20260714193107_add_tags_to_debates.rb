class AddTagsToDebates < ActiveRecord::Migration[8.1]
  def change
    add_column :debates, :tags, :string, array: true, default: []
    add_index :debates, :tags, using: :gin
  end
end
