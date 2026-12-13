class EnforceSingleProjectPerHackatimeProject < ActiveRecord::Migration[8.1]
  def change
    remove_index :project_hackatime_projects, name: "index_project_hackatime_projects_uniqueness", if_exists: true

    unless index_exists?(:project_hackatime_projects, :hackatime_project_id, unique: true, name: "index_project_hackatime_projects_on_hackatime_project_id_unique")
      add_index :project_hackatime_projects, :hackatime_project_id, unique: true, name: "index_project_hackatime_projects_on_hackatime_project_id_unique"
    end
  end
end
