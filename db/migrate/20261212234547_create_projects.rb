class CreateProjects < ActiveRecord::Migration[8.1]
  def change
    create_table :projects do |t|
      t.text :code_url
      t.text :playable_url
      t.text :description

      t.timestamps
    end
  end
end
