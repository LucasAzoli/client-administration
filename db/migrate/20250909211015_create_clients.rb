class CreateClients < ActiveRecord::Migration[8.0]
  def change
    create_table :clients do |t|
      t.string :name
      t.string :address
      t.string :city
      t.string :state
      t.string :cep
      t.string :phone
      t.string :cpf

      t.timestamps
    end
    add_index :clients, :cpf
  end
end
