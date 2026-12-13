# == Schema Information
#
# Table name: projects
#
#  id           :bigint           not null, primary key
#  code_url     :text
#  description  :text
#  name         :string
#  playable_url :text
#  created_at   :datetime         not null
#  updated_at   :datetime         not null
#  user_id      :bigint           not null
#
# Indexes
#
#  index_projects_on_user_id  (user_id)
#
# Foreign Keys
#
#  fk_rails_...  (user_id => users.id)
#
class Project < ApplicationRecord
  belongs_to :user

  has_one_attached :screenshot

  has_many :devlogs
  has_many :project_hackatime_projects, dependent: :destroy
  has_many :hackatime_projects, through: :project_hackatime_projects
end
