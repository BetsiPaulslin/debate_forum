# app/services/admin_notifier.rb

class AdminNotifier
  def self.report_auto_resolved(report)
    # Notify admins via notification or email
    User.where(admin: true).each do |admin|
      Notification.create!(
        user: admin,
        category: "moderation_auto_resolve",
        message: "Report ##{report.id.to_s[0..6]} was auto-resolved by AI.",
        metadata: {
          report_id: report.id,
          action: report.action_taken,
          confidence: report.ai_confidence_score
        }
      )
    end
  end
end
