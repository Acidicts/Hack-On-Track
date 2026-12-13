class DashboardController < ApplicationController
  before_action :require_login
  before_action :require_setup

  def index
    # Filler data until real project/ticket models are wired up.
    @tickets = 12

    @stats = [
      { label: "Tickets", value: @tickets, note: "ready to spend" },
      { label: "Hours logged", value: 8.5, note: "this week" },
      { label: "Projects", value: 2, note: "1 shipped" },
      { label: "Streak", value: "3 days", note: "keep it going" }
    ]

    @projects = [
      {
        name: "Train Tracker",
        description: "A simple app to log routes and arrivals for my model railway.",
        status: "In progress",
        hours: 5.0,
        updated: "2 hours ago"
      },
      {
        name: "Recipe Box",
        description: "Collects family recipes with tags and a quick search.",
        status: "Shipped",
        hours: 3.5,
        updated: "3 days ago"
      }
    ]

    @next_steps = [
      { text: "Read the guide and set up your first Rails app", done: true },
      { text: "Log your first hour on a project", done: true },
      { text: "Ship your project for review", done: false },
      { text: "Redeem your tickets in the shop", done: false }
    ]

    @activity = [
      { text: "You logged 1.5 hours on <strong>Train Tracker</strong>.", time: "2 hours ago" },
      { text: "You shipped <strong>Recipe Box</strong> for review.", time: "3 days ago" },
      { text: "You earned <strong>5 tickets</strong>.", time: "3 days ago" },
      { text: "Welcome to Hack On Track! Your account is ready.", time: "1 week ago" }
    ]
  end
end
