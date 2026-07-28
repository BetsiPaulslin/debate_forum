# app/controllers/admin/dashboard_controller.rb
class Admin::DashboardController < ApplicationController
  before_action :authenticate_user!
  before_action :require_admin
  PER_PAGE = 10
  def index
    @active_tab = params[:tab] || "overview"
  end

  # Turbo endpoint for lazy loading tab content
  def tab
    @tab = params[:tab] || "overview"
    load_tab_data(@tab)
  end

  private

  def load_tab_data(tab)
    case tab
    when "overview"
      @attention_items = fetch_attention_items
      @upcoming_transitions = fetch_upcoming_transitions
      @recent_activities = fetch_recent_activities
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

  def fetch_attention_items
    [
      { icon: "⚠️", title: "Pending Reviews", description: "3 debates awaiting review", action: "Review now" },
      { icon: "🔔", title: "Expiring Soon", description: "2 debates ending in 24 hours", action: "Take action" }
    ]
  end

  def fetch_upcoming_transitions
    [
      { debate_title: "Climate Change Debate", next_phase: "voting", time: 2.hours.from_now },
      { debate_title: "Economic Policy", next_phase: "closing", time: 5.hours.from_now }
    ]
  end

  def fetch_recent_activities
    [
      { icon: "📝", message: "New debate created: <strong>Tech Ethics</strong>", time: 30.minutes.ago },
      { icon: "👤", message: "User <strong>@john_doe</strong> joined", time: 1.hour.ago }
    ]
  end

  def fetch_recent_users
    User.all.limit(5)
  end

  def fetch_user_activity
    {
      sign_ups: 12,
      comments: 89,
      debates_created: 15,
      votes_cast: 234
    }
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
