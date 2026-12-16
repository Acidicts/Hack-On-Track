require 'rails_helper'

# == Schema Information
#
# Table name: projects
#
#  id             :bigint           not null, primary key
#  ai_declaration :text
#  code_url       :text
#  description    :text
#  name           :string
#  playable_url   :text
#  created_at     :datetime         not null
#  updated_at     :datetime         not null
#  user_id        :bigint           not null
#
# Indexes
#
#  index_projects_on_user_id  (user_id)
#
# Foreign Keys
#
#  fk_rails_...  (user_id => users.id)
#
RSpec.describe Project, type: :model do
  pending "add some examples to (or delete) #{__FILE__}"
end
