# app/jobs/analyze_report_job.rb

class AnalyzeReportJob < ApplicationJob
  queue_as :default
  retry_on StandardError, wait: 5, attempts: 3

  def perform(report_id)
    report = ModerationReport.find(report_id)

    # Only analyze if still pending
    return unless report.status == "pending"

    result = report.analyze_with_ai!

    # Broadcast to admin if auto-resolved
    if report.status == "resolved"
      # Notify admins
      AdminNotifier.report_auto_resolved(report)
    end

    result
  end
end
