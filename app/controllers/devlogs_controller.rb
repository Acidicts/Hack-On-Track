class DevlogsController < ApplicationController
  before_action :require_login
  before_action :set_devlog, except: :create

  def create
  end

  def update
  end

  def destroy
  end

  private
  def set_devlog
    devlog = Devlog.find_by(id: params.dig(:devlog, :id))
    @devlog = current_user&.admin? || devlog.user == current_user ? devlog : nil
  end
end
