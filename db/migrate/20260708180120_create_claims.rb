class CreateClaims < ActiveRecord::Migration[8.1]
  def change
    create_enum :claim_stance, [ "pro", "con" ]

  create_table :claims, id: :uuid do |t|
      t.string :title, null: false, default: ""
      t.text :body, null: false, default: ""
      t.enum :stance, enum_type: :claim_stance

      t.references :user, null: false, foreign_key: true, type: :uuid
      t.references :debate, null: false, foreign_key: true, type: :uuid

      t.timestamps
    end
  end
end
