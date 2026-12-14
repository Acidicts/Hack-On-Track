require 'rails_helper'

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
RSpec.describe Ship, type: :model do
  pending "add some examples to (or delete) #{__FILE__}"
end
