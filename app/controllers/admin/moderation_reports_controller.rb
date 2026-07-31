class Admin::ModerationReportsController < ApplicationController
  before_action :authenticate_user!
  before_action :check_admin
  before_action :set_report, only: [ :warn_user, :suspend_user, :ban_user, :resolve ]

  def warn_user
    if @report.resolve!("warn_user", current_user.id, params[:reason] || "User warned")
      # Send warning notification
      Notification.create!(
        user: @report.reported_user,
        category: "moderation_action",
        message: "You have been warned for: #{@report.reason}",
        metadata: {
          report_id: @report.id,
          action: "warn_user",
          reason: params[:reason] || @report.reason
        }
      )
      @report.notify_reporter!
      calculate_stats

      respond_to do |format|
        format.turbo_stream { render :update, locals: { notice: "User warned successfully." } }
        format.html { redirect_to admin_dashboard_tab_path(tab: "moderation"), notice: "User warned successfully." }
      end
    else
      respond_to do |format|
        format.turbo_stream
        format.html { redirect_to admin_dashboard_tab_path(tab: "moderation"), alert: "Failed to warn user." }
      end
    end
  end

  def suspend_user
    suspend_days = params[:days] || 7
    if @report.resolve!("suspend_user", current_user.id, params[:reason] || "User suspended for #{suspend_days} days")
      # Suspend user logic
      @reported_user = @report.reported_user
      @reported_user.suspended_until = suspend_days.to_i.days.from_now
      @reported_user.save!(validate: false)

      Notification.create!(
        user: @report.reported_user,
        category: "moderation_action",
        message: "You have been suspended for #{suspend_days} days",
        metadata: {
          report_id: @report.id,
          action: "suspend_user",
          days: suspend_days,
          reason: params[:reason] || @report.reason
        }
      )
      @report.notify_reporter!
      calculate_stats

      respond_to do |format|
        format.turbo_stream { render :update, locals: { notice: "User suspended for #{suspend_days} days." } }
        format.html { redirect_to admin_dashboard_tab_path(tab: "moderation"), notice: "User suspended for #{suspend_days} days." }
      end
    else
      respond_to do |format|
        format.turbo_stream
        format.html { redirect_to admin_dashboard_tab_path(tab: "moderation"), alert: "Failed to suspend user." }
      end
    end
  end

  def ban_user
    if @report.resolve!("ban_user", current_user.id, params[:reason] || "User banned")
      @reported_user = @report.reported_user
      @reported_user.banned = true
      @reported_user.save!(validate: false)

      Notification.create!(
        user: @report.reported_user,
        category: "moderation_action",
        message: "You have been permanently banned.",
        metadata: {
          report_id: @report.id,
          action: "ban_user",
          reason: params[:reason] || @report.reason
        }
      )
      @report.notify_reporter!
      calculate_stats

      respond_to do |format|
        format.turbo_stream { render :update, locals: { notice: "User banned successfully." } }
        format.html { redirect_to admin_dashboard_tab_path(tab: "moderation"), notice: "User banned successfully." }
      end
    else
      respond_to do |format|
        format.turbo_stream
        format.html { redirect_to admin_dashboard_tab_path(tab: "moderation"), alert: "Failed to ban user." }
      end
    end
  end

  def resolve
    if @report.resolve!("no_action", current_user.id, params[:reason] || "Resolved")
      calculate_stats
      respond_to do |format|
        format.turbo_stream { render :update, locals: { notice: "Report resolved successfully." } }
        format.html { redirect_to admin_dashboard_tab_path(tab: "moderation"), notice: "Report resolved successfully." }
      end
    else
      respond_to do |format|
        format.turbo_stream
        format.html { redirect_to admin_dashboard_tab_path(tab: "moderation"), alert: "Failed to resolve report." }
      end
    end
  end

  def resolve_modal
    @report = ModerationReport.find(params[:id])
    respond_to do |format|
      format.turbo_stream { render :resolve_modal }
      format.html { render :resolve_modal }
    end
  end

  private

  def set_report
    @report = ModerationReport.find(params[:id])
  end

  def check_admin
    unless current_user.admin?
      redirect_to root_path, alert: "You are not authorized to access this page."
    end
  end

  def calculate_stats
    @stats = {
      total: ModerationReport.count,
      pending: ModerationReport.pending_count,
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
