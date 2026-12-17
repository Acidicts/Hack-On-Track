require 'rails_helper'

# == Schema Information
#
# Table name: images
#
#  id         :bigint           not null, primary key
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  devlog_id  :bigint           not null
#
# Indexes
#
#  index_images_on_devlog_id  (devlog_id)
#
# Foreign Keys
#
#  fk_rails_...  (devlog_id => devlogs.id)
#
RSpec.describe Image, type: :model do
  pending "add some examples to (or delete) #{__FILE__}"
end
