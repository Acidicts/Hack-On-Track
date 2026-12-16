require 'rails_helper'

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
#  ship_id     :bigint           not null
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
RSpec.describe Devlog, type: :model do
  pending "add some examples to (or delete) #{__FILE__}"
end
