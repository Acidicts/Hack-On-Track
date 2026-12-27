class GuidesController < ApplicationController
  before_action :require_login
  before_action :set_guide, only: %i[show]

  def index
    @guides = Guide.order(created_at: :desc)
  end

  def show
  end

  private

  def set_guide
    @guide = Guide.find(params[:id])
  end
end
