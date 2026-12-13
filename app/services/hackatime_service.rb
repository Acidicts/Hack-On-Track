require "net/http"
require "json"

class HackatimeService
  BASE_URL = "https://hackatime.hackclub.com".freeze
  PROJECTS_PATH = "/api/v1/authenticated/projects".freeze

  class Error < StandardError; end

  def initialize(user)
    @user = user
  end

  # Fetches projects from Hackatime and syncs them to local HackatimeProject records.
  # Returns an Array<HackatimeProject> for the user.
  def sync_projects!
    projects = fetch_projects
    sync_records(projects)
  end

  # Fetches projects from the Hackatime API.
  # Returns an Array of hashes with keys like "name", "total_seconds", etc.
  def fetch_projects
    token = @user.hackatime_token.to_s
    raise Error, "Hackatime is not connected" if token.blank?

    uri = URI("#{BASE_URL}#{PROJECTS_PATH}")
    request = Net::HTTP::Get.new(uri)
    request["Authorization"] = "Bearer #{token}"
    request["Accept"] = "application/json"

    response = Net::HTTP.start(
      uri.hostname,
      uri.port,
      use_ssl: uri.scheme == "https",
      open_timeout: 5,
      read_timeout: 10
    ) do |http|
      http.request(request)
    end

    unless response.is_a?(Net::HTTPSuccess)
      raise Error, "Hackatime API request failed (#{response.code})"
    end

    body = JSON.parse(response.body)
    Array(body["projects"])
  rescue JSON::ParserError => e
    raise Error, "Invalid Hackatime API response: #{e.message}"
  end

  private

  def sync_records(projects)
    names = projects.filter_map { |p| p["name"].presence }
    return @user.hackatime_projects.where(name: names).order(:name) if names.empty?

    projects.each do |project|
      name = project["name"].to_s
      next if name.blank?

      record = HackatimeProject.find_or_initialize_by(user: @user, name: name)
      record.seconds = project["total_seconds"].to_i if project.key?("total_seconds")
      record.save! if record.new_record? || record.changed?
    end

    @user.hackatime_projects.where(name: names).order(:name)
  end
end
