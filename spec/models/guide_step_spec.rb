require 'rails_helper'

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
RSpec.describe GuideStep, type: :model do
  pending "add some examples to (or delete) #{__FILE__}"
end
