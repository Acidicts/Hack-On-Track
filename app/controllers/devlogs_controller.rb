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
    @project = current_user.devlogs.find(params[:id])
  end
end
