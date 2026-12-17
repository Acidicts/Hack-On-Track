# == Schema Information
#
# Table name: projects
#
#  id             :bigint           not null, primary key
#  ai_declaration :text
#  code_url       :text
#  description    :text
#  name           :string
#  playable_url   :text
#  created_at     :datetime         not null
#  updated_at     :datetime         not null
#  user_id        :bigint           not null
#
# Indexes
#
#  index_projects_on_user_id  (user_id)
#
# Foreign Keys
#
#  fk_rails_...  (user_id => users.id)
#
FactoryBot.define do
  factory :project do
    name { "Test Project" }
    code_url { "https://example.com/code" }
    playable_url { "https://example.com/play" }
    description { "MyText" }

    after(:build) do |project|
      project.screenshot.attach(
        io: StringIO.new(File.binread(Rails.root.join("public/icon.png"))),
        filename: "screenshot.png",
        content_type: "image/png"
      )
    end
  end
end
