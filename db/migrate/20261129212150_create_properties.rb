class CreateProperties < ActiveRecord::Migration[8.1]
  def change
    create_table :properties do |t|
      t.string :name
      t.string :city
      t.string :country
      t.text :description

      t.timestamps
    end
  end
end
