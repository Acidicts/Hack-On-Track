class ReferralsController < ApplicationController
  before_action :redirect_login, only: %i[index new]

  TOP_REFERRERS = 5

  def index
    counts = User.joins(projects: :ships)
                 .where(ships: { status: :approved })
                 .where.not(referred_by_id: nil)
                 .group(:referred_by_id)
                 .distinct
                 .count(:id)

    referrers = User.where(id: counts.keys).index_by(&:id)
    ranked_ids = counts.keys.sort_by { |id| [ -counts[id], referrers[id].created_at, id ] }

    @leaderboard = ranked_ids.first(TOP_REFERRERS).each_with_index.map do |id, index|
      { rank: index + 1, user: referrers[id], referrals: counts[id] }
    end

    current_position = ranked_ids.index(current_user.id)
    @current_user_rank = current_position ? current_position + 1 : ranked_ids.size + 1
    @current_user_referrals = counts.fetch(current_user.id, 0)
    @pending_referrals = User.where(referred_by_id: current_user.id).count - @current_user_referrals
    @referral_link = "#{request.base_url}/referrals/#{current_user.referral_id}"

    if current_user.admin?
      @total_approved_referrals = User.joins(projects: :ships)
                                      .where(ships: { status: :approved })
                                      .where.not(referred_by_id: nil)
                                      .count(:id)
      @total_pending_referrals = User.joins(projects: :ships)
                                     .where.not(ships: { status: :approved })
                                     .where.not(referred_by_id: nil)
                                     .count(:id)
    end
  end

  def new
    referrer = User.find_by(referral_id: params[:referral_id]) if params[:referral_id].present?

    if referrer.nil?
      return redirect_to dashboard_path, alert: "That referral link isn't valid."
    end

    if referrer.id == current_user.id
      return redirect_to dashboard_path, notice: "You can't refer yourself."
    end

    current_user.set_referred_by(referrer)
    redirect_to dashboard_path
  end

  private

  def redirect_login
    unless logged_in?
      redirect_to hack_club_auth_path(redirect_path: request.fullpath)
    end
  end
end
