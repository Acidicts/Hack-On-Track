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
class User < ApplicationRecord
  validates :hack_club_id, presence: true, uniqueness: true

  has_many :projects, dependent: :destroy
  has_many :hackatime_projects, dependent: :destroy

  def self.from_hack_club_identity(identity, token_data = {})
    user = find_or_initialize_by(hack_club_id: identity.fetch("id"))

    attrs = {
      email: identity["primary_email"],
      first_name: identity["first_name"],
      last_name: identity["last_name"],
      slack_id: identity["slack_id"],
      verification_status: identity["verification_status"]
    }

    attrs[:name] = [identity["first_name"], identity["last_name"]].compact_blank.join(" ").presence

    if token_data["access_token"].present?
      attrs[:access_token] = token_data["access_token"]
      attrs[:refresh_token] = token_data["refresh_token"] if token_data["refresh_token"].present?
      attrs[:token_expires_at] = token_data["expires_in"].to_i.seconds.from_now if token_data["expires_in"].present?
    end

    user.assign_attributes(attrs)
    user.save!
    user
  end

  def display_name
    name.presence || [first_name, last_name].compact_blank.join(" ").presence || email.presence || "Hack Clubber"
  end
end
