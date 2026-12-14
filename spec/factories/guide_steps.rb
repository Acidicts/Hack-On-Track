# == Schema Information
#
# Table name: guide_steps
#
#  id         :bigint           not null, primary key
#  content    :text
#  name       :string
#  step       :integer
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  guide_id   :bigint           not null
#
# Indexes
#
#  index_guide_steps_on_guide_id  (guide_id)
#
# Foreign Keys
#
#  fk_rails_...  (guide_id => guides.id)
#
FactoryBot.define do
  factory :guide_step do
    guide { nil }
    name { "MyString" }
    step { 1 }
    content { "MyText" }
  end
end
