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
class Project < ApplicationRecord
  belongs_to :user

  has_one_attached :screenshot

  has_many :devlogs, dependent: :destroy
  has_many :ships, dependent: :destroy
  has_many :project_hackatime_projects, dependent: :destroy
  has_many :hackatime_projects, through: :project_hackatime_projects

  normalizes :name, :description, :code_url, :playable_url, with: ->(value) { value.is_a?(String) ? value.strip.presence : value }

  validates :name, presence: true, length: { maximum: 120 }
  validates :description, presence: true, length: { maximum: 5_000 }
  validates :code_url, :playable_url, length: { maximum: 2_000 }, allow_blank: true
  validate :code_url_must_be_http
  validate :playable_url_must_be_http

  validates :screenshot,
            attached: true,
            content_type: [ "image/png", "image/jpeg", "image/webp", "image/gif" ],
            size: { less_than: 10.megabytes }

  def total_time
    self.devlogs.sum(:seconds)
  end

  def total_approved_time
    self.ships.where(status: :approved).sum(:approved_seconds)
  end

  def total_unshipped_time
    self.devlogs.where(ship: nil).sum(:seconds)
  end

  def unclaimed_devlogs
    self.devlogs.where(ship: nil)
  end

  def status
    latest_devlog_at = devlogs.maximum(:created_at)
    latest_ship = ships.order(created_at: :desc).first

    return "in progress" if latest_devlog_at.nil? && latest_ship.nil?
    return "in progress" if latest_ship.nil?
    return latest_ship.status.to_s if latest_devlog_at.nil?

    latest_devlog_at >= latest_ship.created_at ? "in progress" : latest_ship.status.to_s
  end

  def shippable
    breakdown = {
      "15-mins": self.devlogs.where(ship: nil).sum(:seconds) >= 15 * 60,
      "no-pending": !self.ships.where(status: :pending).any?,
      "valid-code-url": validate_url(self.code_url),
      "valid-playable-url": validate_url(self.playable_url),
      "1-devlog": self.devlogs.where(ship: nil).count >= 1
    }

    {
      overall: breakdown.values.all?,
      breakdown: breakdown
    }
  end

  def validate_url(url)
    return false unless url.is_a?(String)

    uri = URI.parse(url.strip)
    return false unless uri.is_a?(URI::HTTP) || uri.is_a?(URI::HTTPS)
    return false if uri.host.nil? || uri.host.empty?

    # Require at least one dot in the host (blocks single-word hostnames like "http://localhost")
    return false unless uri.host.include?(".")

    true
  rescue URI::InvalidURIError
    false
  end

  private

  def code_url_must_be_http
    errors.add(:code_url, "must be a valid http(s) URL") unless valid_http_url?(code_url)
  end

  def playable_url_must_be_http
    errors.add(:playable_url, "must be a valid http(s) URL") unless valid_http_url?(playable_url)
  end

  def valid_http_url?(value)
    return true if value.blank?

    uri = URI.parse(value)
    uri.is_a?(URI::HTTP) && uri.host.present?
  rescue URI::InvalidURIError
    false
  end
end
