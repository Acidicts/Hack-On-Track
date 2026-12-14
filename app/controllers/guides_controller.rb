class GuidesController < ApplicationController
  before_action :require_login
  before_action :require_admin, only: %i[new edit create update destroy]
  before_action :set_guide, only: %i[show edit update destroy]

  def index
    @guides = Guide.order(created_at: :desc)
  end

  def show
  end

  def new
    @guide = Guide.new
  end

  def edit
  end

  def create
    @guide = Guide.new(guide_params)

    if @guide.save
      redirect_to @guide, notice: "Guide was created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    if @guide.update(guide_params)
      redirect_to @guide, notice: "Guide was updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @guide.destroy
    redirect_to guides_path, notice: "Guide was deleted."
  end

  private

  def set_guide
    @guide = Guide.find(params[:id])
  end

  def guide_params
    params.require(:guide).permit(:name, :description)
  end
end
