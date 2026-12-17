# == Schema Information
#
# Table name: ships
#
#  id               :bigint           not null, primary key
#  approved_seconds :bigint
#  description      :text
#  name             :string
#  status           :integer
#  created_at       :datetime         not null
#  updated_at       :datetime         not null
#  project_id       :bigint           not null
#
# Indexes
#
#  index_ships_on_project_id  (project_id)
#
# Foreign Keys
#
#  fk_rails_...  (project_id => projects.id)
#
class Ship < ApplicationRecord
  belongs_to :project
  has_many :devlogs, dependent: :nullify

  attribute :status, :integer
  enum :status, {
    pending: 0,
    approved: 1,
    rejected: 2,
    awaiting_approval: 3
  }, default: :pending

  attribute :approved_seconds, :integer, default: 0

  def total_time
    self.devlogs.sum(:seconds)
  end
end
