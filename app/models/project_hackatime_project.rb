# == Schema Information
#
# Table name: project_hackatime_projects
#
#  id                   :bigint           not null, primary key
#  created_at           :datetime         not null
#  updated_at           :datetime         not null
#  hackatime_project_id :bigint           not null
#  project_id           :bigint           not null
#
# Indexes
#
#  index_project_hackatime_projects_on_hackatime_project_id         (hackatime_project_id)
#  index_project_hackatime_projects_on_hackatime_project_id_unique  (hackatime_project_id) UNIQUE
#  index_project_hackatime_projects_on_project_id                   (project_id)
#
# Foreign Keys
#
#  fk_rails_...  (hackatime_project_id => hackatime_projects.id)
#  fk_rails_...  (project_id => projects.id)
#
class ProjectHackatimeProject < ApplicationRecord
  belongs_to :project
  belongs_to :hackatime_project

  validates :hackatime_project_id, uniqueness: true
  validate :hackatime_project_belongs_to_same_user

  private

  def hackatime_project_belongs_to_same_user
    return if project.blank? || hackatime_project.blank?
    return if project.user_id == hackatime_project.user_id

    errors.add(:hackatime_project, "must belong to the same user as the project")
  end
end
