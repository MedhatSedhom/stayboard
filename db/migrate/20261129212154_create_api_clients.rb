class CreateApiClients < ActiveRecord::Migration[8.1]
  def change
    create_table :api_clients do |t|
      t.string :name
      t.string :token_digest

      t.timestamps
    end
    add_index :api_clients, :token_digest, unique: true
  end
end
