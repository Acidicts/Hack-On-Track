# == Schema Information
#
# Table name: guide_progresses
#
#  id            :bigint           not null, primary key
#  chapter_index :integer          default(0), not null
#  guide_name    :string           not null
#  step_anchor   :string
#  created_at    :datetime         not null
#  updated_at    :datetime         not null
#  user_id       :bigint           not null
#
# Indexes
#
#  index_guide_progresses_on_user_id_and_guide_name  (user_id,guide_name) UNIQUE
#
# Foreign Keys
#
#  fk_rails_...  (user_id => users.id)
#
class GuideProgress < ApplicationRecord
  belongs_to :user

  normalizes :guide_name, with: ->(value) { value.is_a?(String) ? value.strip : value }
  normalizes :step_anchor, with: ->(value) { value.is_a?(String) ? value.strip.presence : value }

  validates :guide_name, presence: true, uniqueness: { scope: :user_id }, length: { maximum: 100 }
  validates :chapter_index, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validates :step_anchor, length: { maximum: 255 }, allow_blank: true
end
