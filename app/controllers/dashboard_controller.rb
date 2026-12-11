class DashboardController < ApplicationController
  before_action :require_login
  before_action :require_setup

  def index
  end
end
