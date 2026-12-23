require 'rails_helper'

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
RSpec.describe Ship, type: :model do
  let(:project) { create(:project, user: create(:user)) }

  it "requires a name and description" do
    ship = build(:ship, project: project, name: " ", description: " ")

    expect(ship).not_to be_valid
    expect(ship.errors[:name]).to be_present
    expect(ship.errors[:description]).to be_present
  end

  it "enforces name and description length limits" do
    ship = build(:ship, project: project, name: "a" * 121, description: "b" * 5_001)

    expect(ship).not_to be_valid
    expect(ship.errors[:name]).to be_present
    expect(ship.errors[:description]).to be_present
  end
end
