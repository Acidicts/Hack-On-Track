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
class Image < ApplicationRecord
  belongs_to :devlog

  has_one_attached :image

  validates :image,
            attached: true,
            content_type: [ "image/png", "image/jpeg", "image/webp", "image/gif" ],
            size: { less_than: 10.megabytes }
end
