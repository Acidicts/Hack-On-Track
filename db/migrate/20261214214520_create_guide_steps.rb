class CreateGuideSteps < ActiveRecord::Migration[8.1]
  def change
    create_table :guide_steps do |t|
      t.references :guide, null: false, foreign_key: true
      t.string :name
      t.integer :step
      t.text :content

      t.timestamps
    end
  end
end
