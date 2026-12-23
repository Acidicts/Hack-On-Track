class DashboardController < ApplicationController
  before_action :require_login
  before_action :require_setup

  def index
    # Filler data until real project/ticket models are wired up.
    @tickets = current_user.balance

    seconds = current_user.devlogs.joins(:project)
                          .where(projects: { user_id: current_user.id })
                          .where(devlogs: { created_at: Time.current.beginning_of_week.. })
                          .sum(:seconds)
                          .to_i

    projects = current_user.projects.order(created_at: :desc).to_a
    total_times = Devlog.where(project_id: projects.map(&:id)).group(:project_id).sum(:seconds)

    @projects = projects.map do |project|
      status = project.status.to_s
      {
        name: project.name,
        description: project.description,
        status: status.humanize,
        shipped: status == "approved",
        hours: helpers.format_duration(total_times[project.id].to_i),
        updated: "#{helpers.time_ago_in_words(project.updated_at)} ago",
        id: project.id
      }
    end

    shipped_count = @projects.count { |project| project[:shipped] }

    @stats = [
      { label: "Tickets", value: @tickets, note: "ready to spend" },
      { label: "Hours logged", value: (seconds / 3600.0).round(1), note: "this week" },
      { label: "Projects", value: projects.size, note: "#{shipped_count} shipped" },
      current_user.devlog_streak > 0 ? { label: "Streak", value: current_user.devlog_streak, note: "keep it going" } : { label: "Streak", value: "None", note: "start a new one" }
    ]

    @next_steps = [
      # { text: "Read the guide and set up your first Rails app", done: current_user.projects.any? },
      # { text: "Log your first hour on a project", done: current_user.projects.joins(:devlogs).sum(:devlogs.seconds) } > 3600,
      # { text: "Ship your project for review", done: current_user.ships },
      # { text: "Redeem your tickets in the shop", done: current_user.balance > 0 }
      { text: "Make your first project", done: true },
      { text: "Log your first hour on a project", done: true },
      { text: "Ship your project for review", done: true },
      { text: "Redeem your tickets in the shop", done: true }
    ]

    @show_next_steps = @next_steps.any? { |step| !step[:done] }

    @activity = current_user.activities.order(created_at: :desc).map do |activity|
      { text: activity.content, time: activity.time_ago }
    end
  end
end
