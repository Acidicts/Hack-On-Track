# == Schema Information
#
# Table name: users
#
#  id                  :bigint           not null, primary key
#  email               :string
#  first_name          :string
#  hackatime_token     :string
#  hackclub_auth_token :string
#  last_name           :string
#  name                :string
#  role                :integer
#  token_expires_at    :datetime
#  verification_status :string
#  created_at          :datetime         not null
#  updated_at          :datetime         not null
#  hack_club_id        :string           not null
#  referral_id         :string           not null
#  referred_by_id      :bigint
#  slack_id            :string
#
# Indexes
#
#  index_users_on_email           (email)
#  index_users_on_hack_club_id    (hack_club_id) UNIQUE
#  index_users_on_referral_id     (referral_id) UNIQUE
#  index_users_on_referred_by_id  (referred_by_id)
#
# Foreign Keys
#
#  fk_rails_...  (referred_by_id => users.id)
#
class User < ApplicationRecord
  validates :hack_club_id, presence: true, uniqueness: true

  belongs_to :referred_by, class_name: "User", optional: true

  has_many :projects,           dependent: :destroy
  has_many :ships,              through: :projects
  has_many :devlogs,            through: :projects
  has_many :hackatime_projects, dependent: :destroy

  has_many :activities,         dependent: :destroy
  has_many :balance_events,     dependent: :destroy
  has_many :guide_progresses,   dependent: :destroy

  attribute :referral_id, :string, default: -> { SecureRandom.hex(8) }
  validates :referral_id, presence: true, uniqueness: true

  attribute :hackatime_token, :string
  attribute :hackclub_auth_token, :string

  encrypts :hackclub_auth_token

  attribute :role, :integer
  enum :role, {
    user:  0,
    admin: 1
  }, default: :user

  self.filter_attributes += %i[hackatime_token]

  def set_referred_by(user)
    return unless referred_by.nil?
    return if user.id == id
    update!(referred_by: user)
    invite_to_slack_channel
  end

  def slack_pfp_url
    SlackBotService.new().get_pfp_image(self.slack_id)
  end

  def self.from_hack_club_identity(identity, token_data = {}, access_token)
    hack_club_id = identity.fetch("id")

    attrs = {
      email: identity["primary_email"],
      first_name: identity["first_name"],
      last_name: identity["last_name"],
      slack_id: identity["slack_id"],
      verification_status: identity["verification_status"]
    }

    attrs[:name] = [ identity["first_name"], identity["last_name"] ].compact_blank.join(" ").presence

    user = find_or_initialize_by(hack_club_id: hack_club_id)
    user.assign_attributes(attrs)
    user.hackclub_auth_token = access_token
    user.save!
    user
  rescue ActiveRecord::RecordNotUnique
    user = find_by!(hack_club_id: hack_club_id)
    user.update!(attrs)
    user
  end

  def display_name
    name.presence || [ first_name, last_name ].compact_blank.join(" ").presence || email.presence || "Hack Clubber"
  end

  def devlog_streak(zone: Time.zone)
    dates = devlogs
            .pluck(:created_at)
            .map { |t| t.in_time_zone(zone).to_date }
            .uniq
            .sort
            .reverse

    return 0 if dates.empty?

    today = Time.current.in_time_zone(zone).to_date

    # Streak is broken if the most recent log was before yesterday
    return 0 if dates.first < today - 1.day

    streak = 1
    dates.each_cons(2) do |newer_date, older_date|
      break unless newer_date - older_date == 1

      streak += 1
    end

    streak
  end

  def balance
    self.balance_events.where(status: :approved).sum(:change)
  end

  private

  def invite_to_slack_channel
    SlackBotService.new.add_to_channel(slack_id: slack_id)
  rescue StandardError => e
    Rails.logger.warn("Slack invite failed for user #{id}: #{e.class}: #{e.message}")
  end
end
