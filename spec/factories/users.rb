# == Schema Information
#
# Table name: users
#
#  id                  :bigint           not null, primary key
#  access_token        :string
#  email               :string
#  first_name          :string
#  hackatime_token     :string
#  last_name           :string
#  name                :string
#  refresh_token       :string
#  role                :integer
#  token_expires_at    :datetime
#  verification_status :string
#  created_at          :datetime         not null
#  updated_at          :datetime         not null
#  hack_club_id        :string           not null
#  slack_id            :string
#
# Indexes
#
#  index_users_on_email         (email)
#  index_users_on_hack_club_id  (hack_club_id) UNIQUE
#
FactoryBot.define do
  factory :user do
    sequence(:hack_club_id) { |n| "user-#{n}" }
    email { "user@example.com" }
    name { "Test User" }
  end
end
