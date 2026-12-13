class CreateProjectHackatimeProjects < ActiveRecord::Migration[8.1]
  def change
    create_table :project_hackatime_projects do |t|
      t.references :project, null: false, foreign_key: true
      t.references :hackatime_project, null: false, foreign_key: true

      t.timestamps
    end

    add_index :project_hackatime_projects, :hackatime_project_id, unique: true, name: "index_project_hackatime_projects_on_hackatime_project_id_unique"
  end
end
