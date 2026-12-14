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
class BalanceEvent < ApplicationRecord
  belongs_to :user

  attribute :status, :integer
  enum :status, {
    pending: 0,
    approved: 1,
    rejected: 2,
    cancelled: 3,
    undone: 4
  }, default: :pending
end
