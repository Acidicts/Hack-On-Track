class GuideProgress < ApplicationRecord
  belongs_to :user

  normalizes :guide_name, with: ->(value) { value.is_a?(String) ? value.strip : value }
  normalizes :step_anchor, with: ->(value) { value.is_a?(String) ? value.strip.presence : value }

  validates :guide_name, presence: true, uniqueness: { scope: :user_id }, length: { maximum: 100 }
  validates :chapter_index, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validates :step_anchor, length: { maximum: 255 }, allow_blank: true
end
