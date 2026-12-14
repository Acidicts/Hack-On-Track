require 'rails_helper'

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
RSpec.describe BalanceEvent, type: :model do
  pending "add some examples to (or delete) #{__FILE__}"
end
