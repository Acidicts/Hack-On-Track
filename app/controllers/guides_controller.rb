class GuidesController < ApplicationController
  before_action :require_login
  before_action :set_guide, only: %i[show progress]

  rescue_from Guide::NotFound, with: :guide_not_found

  def index
    @guides = Guide::NAMES.map { |name| Guide.find(name) }
  end

  def show
    progress = current_user.guide_progresses.find_by(guide_name: @guide_name)
    @resume_chapter_index, @resume_step_anchor = resume_position(progress)
  end

  def progress
    chapter_index = valid_chapter_index
    step_anchor = normalized_step_anchor

    unless chapter_index && valid_step_anchor?(step_anchor)
      return head :unprocessable_entity
    end

    save_progress(chapter_index, step_anchor)
    head :no_content
  end

  private

  def set_guide
    @guide_name = params[:id]
    @guide = Guide.find(@guide_name)
  end

  def resume_position(progress)
    return [ 0, nil ] unless progress

    chapter_index = progress.chapter_index
    chapter_index = 0 unless chapter_index.between?(0, @guide.sections.size - 1)

    [ chapter_index, progress.step_anchor ]
  end

  def valid_chapter_index
    value = params[:chapter].to_s
    return unless value.match?(/\A\d+\z/)

    index = value.to_i
    index if index.between?(0, @guide.sections.size - 1)
  end

  def normalized_step_anchor
    params[:step].presence&.to_s&.strip&.presence
  end

  def valid_step_anchor?(anchor)
    anchor.nil? || (anchor.length <= 255 && anchor.match?(/\A[A-Za-z0-9_-]+\z/))
  end

  def save_progress(chapter_index, step_anchor)
    progress = current_user.guide_progresses.find_or_initialize_by(guide_name: @guide_name)
    progress.update!(chapter_index: chapter_index, step_anchor: step_anchor)
  rescue ActiveRecord::RecordNotUnique
    progress = current_user.guide_progresses.find_by!(guide_name: @guide_name)
    progress.update!(chapter_index: chapter_index, step_anchor: step_anchor)
  end

  def guide_not_found
    respond_to do |format|
      format.html { render "guides/not_found", status: :not_found }
      format.any { head :not_found }
    end
  end
end
