# == Schema Information
#
# Table name: ships
#
#  id               :bigint           not null, primary key
#  approved_seconds :bigint
#  description      :text
#  name             :string
#  status           :integer
#  created_at       :datetime         not null
#  updated_at       :datetime         not null
#  project_id       :bigint           not null
#
# Indexes
#
#  index_ships_on_project_id  (project_id)
#
# Foreign Keys
#
#  fk_rails_...  (project_id => projects.id)
#
FactoryBot.define do
  factory :ship do
    name { "MyString" }
    description { "MyText" }
    project { nil }
  end
end
