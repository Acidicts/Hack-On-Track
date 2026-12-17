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
FactoryBot.define do
  factory :image do
    devlog { nil }
  end
end
