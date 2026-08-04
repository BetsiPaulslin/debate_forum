# app/controllers/admin/dashboard_controller.rb
class Admin::DashboardController < ApplicationController
  before_action :authenticate_user!
  before_action :require_admin
  PER_PAGE = 10
  def index
    @active_tab = params[:tab] || "debates"
  end

  # Turbo endpoint for lazy loading tab content
  def tab
    @tab = params[:tab] || "debates"
    load_tab_data(@tab)
  end

  private

  def load_tab_data(tab)
    case tab
    when "debates"
      @debate = Debate.new
      @debates = Debate.all
      @categories = Category.all
    when "moderation"
      moderation_reports
    when "users"
      @users = fetch_recent_users
    end
  end

  def fetch_recent_users
    User.all.limit(5)
  end


  def moderation_reports
    @page = (params[:page] || 1).to_i
    @offset = (@page - 1) * PER_PAGE

    # Base query
    query = ModerationReport.includes(:reporter, :reported_user, :reportable)

    # Apply filters
    if params[:status].present? && params[:status] != "All Reports"
      query = query.where(status: params[:status].downcase)
    end

    if params[:reason].present? && params[:reason] != "All Types"
      query = query.where(reason: params[:reason].downcase)
    end

    if params[:search].present?
      query = query.where("details ILIKE ?", "%#{params[:search]}%")
    end

    # Get total count before pagination
    @total_count = query.count

    # Apply pagination
    @reports = query
      .order(created_at: :desc)
      .limit(PER_PAGE)
      .offset(@offset)

    # Pagination metadata
    @total_pages = (@total_count / PER_PAGE.to_f).ceil
    @has_next = @page < @total_pages
    @has_prev = @page > 1

    @stats = {
      total: ModerationReport.count,
      pending: ModerationReport.pending.count,
      resolved: ModerationReport.resolved.count,
      weekly_change: "+#{ModerationReport.where('created_at > ?', 1.week.ago).count} this week",
      resolution_rate:
      if ModerationReport.count > 0
        "#{(ModerationReport.resolved.count.to_f / ModerationReport.count * 100).round}%"
      else
        "0%"
      end
        }
  end
end
