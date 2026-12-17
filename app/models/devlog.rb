# == Schema Information
#
# Table name: devlogs
#
#  id          :bigint           not null, primary key
#  description :text
#  seconds     :bigint
#  title       :string
#  created_at  :datetime         not null
#  updated_at  :datetime         not null
#  project_id  :bigint           not null
#  ship_id     :bigint
#
# Indexes
#
#  index_devlogs_on_project_id  (project_id)
#  index_devlogs_on_ship_id     (ship_id)
#
# Foreign Keys
#
#  fk_rails_...  (project_id => projects.id)
#  fk_rails_...  (ship_id => ships.id)
#
class Devlog < ApplicationRecord
  MINIMUM_SECONDS = 15 * 60

  belongs_to :project
  belongs_to :ship, optional: true
  delegate :user, to: :project

  validates :title, presence: true, length: { maximum: 200 }
  validates :description, presence: true, length: { maximum: 10_000 }

  attribute :seconds, :big_integer, default: MINIMUM_SECONDS
  validates :seconds, numericality: {
    only_integer: true,
    greater_than_or_equal_to: MINIMUM_SECONDS
  }
end
