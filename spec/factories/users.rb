# == Schema Information
#
# Table name: users
#
#  id                  :bigint           not null, primary key
#  email               :string
#  first_name          :string
#  hackatime_token     :string
#  hackclub_auth_token :string
#  last_name           :string
#  name                :string
#  role                :integer
#  token_expires_at    :datetime
#  verification_status :string
#  created_at          :datetime         not null
#  updated_at          :datetime         not null
#  hack_club_id        :string           not null
#  referral_id         :string           not null
#  referred_by_id      :bigint
#  slack_id            :string
#
# Indexes
#
#  index_users_on_email           (email)
#  index_users_on_hack_club_id    (hack_club_id) UNIQUE
#  index_users_on_referral_id     (referral_id) UNIQUE
#  index_users_on_referred_by_id  (referred_by_id)
#
# Foreign Keys
#
#  fk_rails_...  (referred_by_id => users.id)
#
FactoryBot.define do
  factory :user do
    sequence(:hack_club_id) { |n| "user-#{n}" }
    email { "user@example.com" }
    name { "Test User" }

    trait :verified do
      verification_status { "verified" }
    end
  end
end
