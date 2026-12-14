# == Schema Information
#
# Table name: activities
#
#  id         :bigint           not null, primary key
#  content    :text
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  user_id    :bigint           not null
#
# Indexes
#
#  index_activities_on_user_id  (user_id)
#
# Foreign Keys
#
#  fk_rails_...  (user_id => users.id)
#
class Activity < ApplicationRecord
  belongs_to :user

  def time_ago(now = Time.current)
    seconds = [ 0, (now - created_at).to_i ].max

    return "just now" if seconds < 60

    minutes = seconds / 60
    return "#{minutes}min ago" if minutes == 1
    return "#{minutes}mins ago" if minutes < 60

    hours = minutes / 60
    return "#{hours}hr ago" if hours == 1
    return "#{hours}hrs ago" if hours < 24

    days = hours / 24
    return "#{days} day ago" if days == 1
    return "#{days} days ago" if days < 7

    weeks = days / 7
    return "#{weeks} wk ago" if weeks == 1
    return "#{weeks} wks ago" if weeks < 52

    years = days / 365
    return "#{years} yr ago" if years == 1

    "#{years} yrs ago"
  end
end
