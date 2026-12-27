class CreateGuideProgresses < ActiveRecord::Migration[8.1]
  def change
    create_table :guide_progresses do |t|
      t.references :user, null: false, foreign_key: true, index: false
      t.string :guide_name, null: false
      t.integer :chapter_index, null: false, default: 0
      t.string :step_anchor

      t.timestamps
    end

    add_index :guide_progresses, [ :user_id, :guide_name ], unique: true
  end
end
