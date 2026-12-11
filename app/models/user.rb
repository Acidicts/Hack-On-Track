class User < ApplicationRecord
  validates :hack_club_id, presence: true, uniqueness: true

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
