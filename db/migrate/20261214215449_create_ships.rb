class CreateShips < ActiveRecord::Migration[8.1]
  def change
    create_table :ships do |t|
      t.string :name
      t.text :description
      t.references :project, null: false, foreign_key: true

      t.timestamps
    end
  end
end
