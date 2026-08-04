# app/controllers/reports_controller.rb

class ReportsController < ApplicationController
  before_action :authenticate_user!

  REPORTABLE_TYPES = {
    "Claim" => Claim,
    "Reply" => Reply
  }.freeze

  def modal
    @reportable_type = params[:reportable_type]
    @reportable_id = params[:reportable_id]
    @content_preview = get_content_preview(@reportable_type, @reportable_id)

    respond_to do |format|
      format.turbo_stream
    end
  end

  def create
    reportable = REPORTABLE_TYPES.fetch(params[:reportable_type]) do
      raise ActionController::BadRequest, "Invalid reportable type"
    end.find(params[:reportable_id])

    @report = ModerationReport.report_by_user!(
      current_user,
      reportable,
      params[:reason],
      params[:details]
    )

    if @report&.persisted?
      AnalyzeReportJob.perform_later(@report.id)
      respond_to do |format|
        format.turbo_stream
        format.html { redirect_to root_path, notice: "Report submitted." }
      end
    else
      respond_to do |format|
        format.turbo_stream do
          render turbo_stream: turbo_stream.replace("toast", partial: "shared/toast", locals: { message: "Failed to submit report.", type: "error" })
        end
        format.html { redirect_to root_path, alert: "Failed to submit report." }
      end
    end
  end

  private

  def get_content_preview(type, id)
    content = type.constantize.find(id)

    case content
    when Claim
      content.body.truncate(200)
    when Reply
      content.body.truncate(200)
    end
  rescue ActiveRecord::RecordNotFound
    "Content no longer available"
  end
end
