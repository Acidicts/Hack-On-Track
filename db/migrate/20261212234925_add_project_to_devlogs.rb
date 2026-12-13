class AddProjectToDevlogs < ActiveRecord::Migration[8.1]
  def change
    add_reference :devlogs, :project, null: false, foreign_key: true
  end
end
