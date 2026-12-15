class ProjectsController < ApplicationController
  before_action :require_login
  before_action :set_project, only: %i[show edit update destroy]
  before_action :load_hackatime_projects, only: %i[new create edit update]

  def index
    @projects = current_user.projects.with_attached_screenshot.order(created_at: :desc).to_a
    @project_totals = current_user.devlogs.group(:project_id).sum(:seconds)
    @total_time = @project_totals.values.sum
  end

  def show
  end

  def new
    @project = current_user.projects.build
  end

  def create
    @project = current_user.projects.build(project_params)

    if @project.save
      redirect_to @project, notice: "Project was created."
    else
      render :new, status: :unprocessable_entity
    end
  rescue ActiveRecord::RecordNotUnique
    @project.errors.add(:base, "One or more selected Hackatime projects are already linked to another project.")
    render :new, status: :unprocessable_entity
  end

  def edit
  end

  def update
    if @project.update(project_params)
      redirect_to @project, notice: "Project was updated."
    else
      render :edit, status: :unprocessable_entity
    end
  rescue ActiveRecord::RecordNotUnique
    @project.errors.add(:base, "One or more selected Hackatime projects are already linked to another project.")
    render :edit, status: :unprocessable_entity
  end

  def destroy
    @project.destroy
    redirect_to projects_path, notice: "Project was deleted."
  end

  private

  def set_project
    @project = current_user.projects.find(params[:id])
  end

  def load_hackatime_projects
    @hackatime_projects = []
    @hackatime_error = nil
    return unless current_user.hackatime_token.present?

    synced = HackatimeService.new(current_user).sync_projects!
    @hackatime_projects = available_hackatime_projects(synced)
  rescue HackatimeService::Error => e
    @hackatime_error = e.message
    @hackatime_projects = available_hackatime_projects(current_user.hackatime_projects.order(:name))
  rescue StandardError => e
    Rails.logger.error("Hackatime project load failed: #{e.class}: #{e.message}")
    @hackatime_error = "Could not load Hackatime projects."
    @hackatime_projects = available_hackatime_projects(current_user.hackatime_projects.order(:name))
  end

  def available_hackatime_projects(scope)
    linked = ProjectHackatimeProject.select(:hackatime_project_id)
    linked = linked.where.not(project_id: @project.id) if @project&.persisted?

    scope.where.not(id: linked).order(:name)
  end

  def project_params
    permitted = params.require(:project).permit(
      :name,
      :description,
      :code_url,
      :playable_url,
      :screenshot,
      hackatime_project_ids: []
    )

    selected_ids = Array(permitted[:hackatime_project_ids]).reject(&:blank?)
    allowed = current_user.hackatime_projects.where(id: selected_ids)
    allowed = allowed.where.not(
      id: ProjectHackatimeProject.where.not(project_id: @project&.id).select(:hackatime_project_id)
    )

    permitted[:hackatime_project_ids] = allowed.pluck(:id)
    permitted
  end
end
