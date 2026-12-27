class GuidesController < ApplicationController
  before_action :require_login
  before_action :set_guide, only: %i[show]

  def index
    @guides = Guide::NAMES
  end

  def show
    @guide_render = helpers.render_guide(guide: @guide)
  end

  private

  def set_guide
    @guide = params[:id]
  end
end
