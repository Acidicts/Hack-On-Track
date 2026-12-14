require 'rails_helper'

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
RSpec.describe HackatimeProject, type: :model do
  pending "add some examples to (or delete) #{__FILE__}"
end
