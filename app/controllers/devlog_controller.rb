class DevlogController < ApplicationController
  before_action :require_login
  before_action :set_devlog

  def create
  end

  def update
  end

  def destroy
  end

  private
  def set_devlog
    @devlog = Devlog.find_by(id: params.dig(:devlog, :id))
    @devlog = nil unless current_user&.admin? || devlog.user == current_user
  end
end
