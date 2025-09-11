class CreateCommitments < ActiveRecord::Migration[8.0]
  def change
    create_table :commitments do |t|
      t.string :name, null: false
      t.datetime :start_time, null: false
      t.datetime :end_time, null: false

      t.timestamps
    end

    add_index :commitments, :start_time
    add_index :commitments, :end_time
    add_index :commitments, [ :start_time, :end_time ]
  end
end
