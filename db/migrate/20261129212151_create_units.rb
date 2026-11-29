class CreateUnits < ActiveRecord::Migration[8.1]
  def change
    create_table :units do |t|
      t.references :property, null: false, foreign_key: true
      t.string :name
      t.string :kind
      t.integer :capacity
      t.integer :nightly_rate_cents

      t.timestamps
    end
  end
end
