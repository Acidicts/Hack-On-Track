# frozen_string_literal: true


class WingmanService
  def initialize(token: ENV["WINGMAN_API_TOKEN"])
    @token = token
  end
end
