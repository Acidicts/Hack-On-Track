class CreateGuides < ActiveRecord::Migration[8.1]
  def change
    create_table :guides do |t|
      t.string :name
      t.text :description

      t.timestamps
    end
  end
end
