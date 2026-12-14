require 'rails_helper'

# == Schema Information
#
# Table name: guides
#
#  id          :bigint           not null, primary key
#  description :text
#  name        :string
#  created_at  :datetime         not null
#  updated_at  :datetime         not null
#
RSpec.describe Guide, type: :model do
  pending "add some examples to (or delete) #{__FILE__}"
end
