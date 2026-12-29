class ProjectsController < ApplicationController
  before_action :require_login
  before_action :set_project, only: %i[show edit update destroy ship new_ship]
  before_action :load_hackatime_projects, only: %i[new create edit update]

  def index
    @projects = current_user.projects.with_attached_screenshot.order(created_at: :desc).to_a
    @project_totals = current_user.devlogs.group(:project_id).sum(:seconds)
    @total_time = @project_totals.values.sum
  end

  def show
    HackatimeService.new(@project.user).sync_selected!(@project.hackatime_projects.pluck(:name))
    @project_total = @project.devlogs.sum(:seconds)

    @project_stats = [
      [ helpers.format_duration(@project.total_time), @project.devlogs.count ],
      [ helpers.format_duration(@project.total_approved_time), @project.ships.where(status: :approved).count ],
      [ helpers.format_duration(@project.total_unshipped_time), @project.devlogs.where(ship: nil).count ],
      [ helpers.format_duration(@project.unlogged_time, short: true), @project.hackatime_projects.count ] ]

    ships = @project.ships.includes(:devlogs).order(:created_at, :id).to_a
    @ship_positions = ships.each_with_index.to_h { |ship, index| [ ship.id, index + 1 ] }
    @devlogs = (@project.devlogs.to_a + ships).sort_by(&:created_at).reverse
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
    return if @project.ships.where(status: %i[ approved pending ])
    @project.destroy
    redirect_to projects_path, notice: "Project was deleted."
  end

  SHIP_REQUIREMENTS = {
    "15-mins" => "at least 15 minutes of unshipped devlogs",
    "no-pending" => "no pending ships",
    "valid-code-url" => "a valid code URL",
    "valid-playable-url" => "a valid playable URL",
    "1-devlog" => "at least one devlog",
    "user-verified" => "your Hack Club ID is verified",
    "shipping-enabled" => "shipping is enabled for ysws"
  }.freeze

  def new_ship
    @ship = Ship.new
  end

  def ship
    unless ENV["SHIPS_ENABLED"] == "true"
      return redirect_to project_path(@project), alert: "This YSWS has ships paused"
    end

    shippable = @project.shippable
    unless shippable[:overall]
      return redirect_to project_path(@project), alert: unshippable_message(shippable)
    end

    shipped = false
    @project.with_lock do
      shippable = @project.shippable
      if shippable[:overall]
        @project.ships.create!(ship_params.merge(devlogs: @project.devlogs.where(ship: nil)))
        shipped = true
      end
    end

    if shipped
      redirect_to project_path(@project), notice: "Successfully Shipped"
    else
      redirect_to project_path(@project), alert: unshippable_message(shippable)
    end
  rescue ActiveRecord::RecordInvalid => e
    redirect_to project_path(@project), alert: "Could not ship: #{e.record.errors.full_messages.to_sentence}."
  end

  private

  def ship_params
    ship = params[:ship]
    return {} unless ship.respond_to?(:permit)

    ship.permit(:name, :description).to_h.symbolize_keys
  end

  def unshippable_message(shippable)
    unmet = shippable[:breakdown].reject { |_, met| met }.keys
    reasons = unmet.map { |key| SHIP_REQUIREMENTS.fetch(key.to_s, key.to_s) }
    "Cannot ship yet. Missing: #{reasons.to_sentence}."
  end

  def set_project
    if current_user.admin?
      @project = Project.find(params[:id])
    else
      @project = current_user.projects.find(params[:id])
    end
    if @project.nil?
      redirect_to projects_path, alert: "You either don't have permission for this project, or it doesn't exist"
    end
  end

  def load_hackatime_projects
    @hackatime_projects = []
    @hackatime_rows = []
    @hackatime_error = nil
    owner = hackatime_owner
    return unless owner.hackatime_token.present?

    @hackatime_rows = HackatimeService.new(owner).project_rows
    options = @hackatime_rows.map do |row|
      HackatimeProject.new(user: owner, name: row[:name], seconds: row[:seconds])
    end
    @hackatime_projects = available_hackatime_projects(options)
  rescue HackatimeService::Error => e
    @hackatime_error = e.message
    @hackatime_projects = available_hackatime_projects(hackatime_owner.hackatime_projects.order(:name))
  rescue StandardError => e
    Rails.logger.error("Hackatime project load failed: #{e.class}: #{e.message}")
    @hackatime_error = "Could not load Hackatime projects."
    @hackatime_projects = available_hackatime_projects(hackatime_owner.hackatime_projects.order(:name))
  end

  def hackatime_owner
    @project&.user || current_user
  end

  def available_hackatime_projects(options)
    linked_names = ProjectHackatimeProject.joins(:hackatime_project)
                                          .where(hackatime_projects: { user_id: hackatime_owner.id })
                                          .pluck("hackatime_projects.name")

    Array(options)
      .reject { |project| linked_names.include?(project.name) }
      .sort_by { |project| [ -project.seconds.to_i, project.name.to_s.downcase ] }
  end

  def project_params
    permitted = params.require(:project).permit(
      :name,
      :description,
      :code_url,
      :playable_url,
      :screenshot,
      :ai_declaration,
      hackatime_project_names: []
    )

    permitted[:hackatime_project_ids] = selected_hackatime_project_ids(
      permitted.delete(:hackatime_project_names)
    )
    permitted
  end

  def selected_hackatime_project_ids(names)
    selected_names = Array(names).map { |name| name.to_s.strip }.reject(&:blank?).uniq
    return [] if selected_names.empty?

    allowed_names = (@hackatime_projects || []).map(&:name)
    allowed_names |= @project.hackatime_projects.pluck(:name) if @project&.persisted?
    selected_names &= allowed_names
    return [] if selected_names.empty?

    rows = (@hackatime_rows || []).select { |row| selected_names.include?(row[:name]) }
    HackatimeService.new(hackatime_owner).sync_selected!(selected_names, rows).pluck(:id)
  end
end
