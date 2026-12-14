# == Schema Information
#
# Table name: hackatime_projects
#
#  id         :bigint           not null, primary key
#  name       :string
#  seconds    :bigint
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  user_id    :bigint           not null
#
# Indexes
#
#  index_hackatime_projects_on_user_id           (user_id)
#  index_hackatime_projects_on_user_id_and_name  (user_id,name) UNIQUE
#
# Foreign Keys
#
#  fk_rails_...  (user_id => users.id)
#
class HackatimeProject < ApplicationRecord
  belongs_to :user
  has_many :project_hackatime_projects, dependent: :destroy
  has_many :projects, through: :project_hackatime_projects

  validates :name, presence: true, length: { maximum: 255 }, uniqueness: { scope: :user_id }
  validates :seconds, numericality: { only_integer: true, greater_than_or_equal_to: 0 }, allow_nil: true
end
