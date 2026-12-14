# == Schema Information
#
# Table name: balance_events
#
#  id         :bigint           not null, primary key
#  action     :text
#  change     :integer
#  status     :integer
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  user_id    :bigint           not null
#
# Indexes
#
#  index_balance_events_on_user_id  (user_id)
#
# Foreign Keys
#
#  fk_rails_...  (user_id => users.id)
#
FactoryBot.define do
  factory :balance_event do
    change { 1 }
    action { "MyText" }
    user { nil }
  end
end
