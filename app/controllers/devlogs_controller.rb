class DevlogsController < ApplicationController
  before_action :require_login
  before_action :set_devlog, except: :create

  def create
    @project = current_user.projects.find(params[:project_id].to_s)
    return redirect_to project_path(@project), alert: "Not enough unlogged time, try again after 15 minutes of coding." unless @project.unlogged_time >= 15 * 60

    @project.with_lock do
      devlog = @project.devlogs.new(devlog_params.merge(seconds: @project.unlogged_time))
      if devlog.save
        redirect_to project_path(@project), notice: "Devlog Created"
      else
        redirect_to project_path(@project), alert: devlog.errors.full_messages.to_sentence
      end
    end
  end

  def update
    unless @devlog.ship.nil?
      return redirect_to project_path(@devlog.project), alert: "You cannot delete a shipped devlog"
    end
    if @devlog.update(devlog_params)
      redirect_to project_path(@project), notice: "Devlog updated."
    else
      redirect_to project_path(@project), alert: @devlog.errors.full_messages.to_sentence
    end
  end

  def destroy
    unless @devlog.ship.nil?
      return redirect_to project_path(@devlog.project), alert: "You cannot delete a shipped devlog"
    end
    @devlog.destroy
    redirect_to project_path(@project), notice: "Devlog deleted."
  end

  private
  def set_devlog
    @devlog = current_user.devlogs.find(params[:id])
    @project = @devlog.project
  end

  def devlog_params
    params.require(:devlog).permit(
      :title,
      :description
    )
  end
end
