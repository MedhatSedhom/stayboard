class CreateBookings < ActiveRecord::Migration[8.1]
  def change
    create_table :bookings do |t|
      t.references :unit, null: false, foreign_key: true
      t.references :guest, null: false, foreign_key: true
      t.date :check_in, null: false
      t.date :check_out, null: false
      t.integer :guests_count
      t.string :status, null: false, default: "pending"
      t.integer :total_cents
      t.string :reference

      t.timestamps
    end
    add_index :bookings, :reference, unique: true
    add_index :bookings, [ :unit_id, :check_in, :check_out ]
  end
end
