class GuidesController < ApplicationController
  before_action :require_login
  before_action :set_guide, only: %i[show]

  def index
    @guides = Guide::NAMES
  end

  def show
  end

  private

  def set_guide
    @guide_name = params[:id]
    @guide = Guide.find(@guide_name)
  end
end
