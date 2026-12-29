require "rails_helper"

# == Schema Information
#
# Table name: guide_progresses
#
#  id            :bigint           not null, primary key
#  chapter_index :integer          default(0), not null
#  guide_name    :string           not null
#  step_anchor   :string
#  created_at    :datetime         not null
#  updated_at    :datetime         not null
#  user_id       :bigint           not null
#
# Indexes
#
#  index_guide_progresses_on_user_id_and_guide_name  (user_id,guide_name) UNIQUE
#
# Foreign Keys
#
#  fk_rails_...  (user_id => users.id)
#
RSpec.describe GuideProgress, type: :model do
  let(:user) { create(:user) }
  let(:other_user) { create(:user) }

  it "is valid with a user, guide name, and chapter index" do
    progress = described_class.new(user: user, guide_name: "blog", chapter_index: 0)

    expect(progress).to be_valid
  end

  it "requires a guide name" do
    progress = described_class.new(user: user, guide_name: "", chapter_index: 0)

    expect(progress).not_to be_valid
    expect(progress.errors[:guide_name]).to be_present
  end

  it "requires a unique guide name per user" do
    described_class.create!(user: user, guide_name: "blog", chapter_index: 0)
    duplicate = described_class.new(user: user, guide_name: "blog", chapter_index: 1)
    same_name_other_user = described_class.new(user: other_user, guide_name: "blog", chapter_index: 0)

    expect(duplicate).not_to be_valid
    expect(duplicate.errors[:guide_name]).to be_present
    expect(same_name_other_user).to be_valid
  end

  it "rejects negative or non-integer chapter indexes" do
    negative = described_class.new(user: user, guide_name: "blog", chapter_index: -1)
    fractional = described_class.new(user: user, guide_name: "blog", chapter_index: 1.5)

    expect(negative).not_to be_valid
    expect(fractional).not_to be_valid
  end

  it "allows a blank step anchor and strips surrounding whitespace" do
    blank = described_class.new(user: user, guide_name: "blog", chapter_index: 0, step_anchor: "   ")
    padded = described_class.new(user: user, guide_name: "blog", chapter_index: 0, step_anchor: " chapter-1-setup-1 ")

    expect(blank.step_anchor).to be_nil
    expect(blank).to be_valid
    expect(padded.step_anchor).to eq("chapter-1-setup-1")
  end

  it "rejects step anchors longer than 255 characters" do
    progress = described_class.new(user: user, guide_name: "blog", chapter_index: 0, step_anchor: "a" * 256)

    expect(progress).not_to be_valid
    expect(progress.errors[:step_anchor]).to be_present
  end
end
