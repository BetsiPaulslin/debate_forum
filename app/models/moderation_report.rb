# app/models/moderation_report.rb

class ModerationReport < ApplicationRecord
  # ============================================
  # ENUMS
  # ============================================

  enum :status, {
    pending: "pending",
    ai_reviewed: "ai_reviewed",
    resolved: "resolved"
  }, validate: true

  enum :reason, {
    harassment: "harassment",
    personal_attack: "personal_attack",
    spam: "spam",
    toxic_language: "toxic_language",
    misinformation: "misinformation",
    inappropriate: "inappropriate",
    other: "other"
  }, validate: true

  enum :action_taken, {
    no_action: "no_action",
    warn_user: "warn_user",
    suspend_user: "suspend_user",
    ban_user: "ban_user"
  }, prefix: true

  # ============================================
  # ASSOCIATIONS
  # ============================================

  belongs_to :reporter, class_name: "User"
  belongs_to :moderator, class_name: "User", optional: true
  belongs_to :reported_user, class_name: "User"
  belongs_to :reportable, polymorphic: true  # Claim, Reply

  # ============================================
  # VALIDATIONS
  # ============================================

  validates :reason, presence: true
  validates :status, presence: true
  validates :reporter_id, presence: true
  validates :reported_user_id, presence: true
  validates :reportable_id, presence: true
  validates :reportable_type, presence: true

  validates :ai_confidence_score,
            numericality: { greater_than_or_equal_to: 0, less_than_or_equal_to: 1, allow_nil: true }
  validates :ai_confidence_action,
            numericality: { greater_than_or_equal_to: 0, less_than_or_equal_to: 1, allow_nil: true }

  # ============================================
  # CALLBACKS
  # ============================================

  before_validation :set_default_status, on: :create

  # ============================================
  # SCOPES
  # ============================================

  scope :pending_reports, -> { where(status: "pending") }
  scope :resolved_reports, -> { where(status: [ "resolved" ]) }
  scope :ai_reported, -> { where(reporter_id: User.ai_user) }
  scope :human_reported, -> { where.not(reporter_id: User.ai_user) }
  scope :ai_resolved, -> { where(moderator_id: User.ai_user) }
  scope :human_resolved, -> { where.not(moderator_id: User.ai_user) }
  scope :by_reason, ->(reason) { where(reason: reason) }
  scope :by_status, ->(status) { where(status: status) }
  scope :recent, -> { order(created_at: :desc) }

  # ============================================
  # INSTANCE METHODS
  # ============================================

  def reported_by_ai?
    reporter_id == User.ai_user&.id
  end

  def reported_by_user?
    !reported_by_ai?
  end

  def resolved_by_ai?
    moderator_id == User.ai_user&.id
  end

  def resolved_by_user?
    !resolved_by_ai?
  end

  def ai_auto_resolved?
    resolved_by_ai? && action_taken.present? && action_taken != "none"
  end

  def needs_human_review?
    status == "pending" || (status == "ai_reviewed" && ai_confidence_action.to_f < 0.85)
  end

  def high_confidence?
    ai_confidence_score.to_f >= 0.85
  end

  def medium_confidence?
    ai_confidence_score.to_f >= 0.70 && ai_confidence_score.to_f < 0.85
  end

  def low_confidence?
    ai_confidence_score.to_f < 0.70
  end

  def resolve!(action, moderator_id = nil, notes = nil)
    update!(
      moderator_id: moderator_id,
      action_taken: action,
      resolution_notes: notes,
      status: "resolved",
      resolved_at: Time.current
    )
  end

  def assign_to_moderator(moderator_id)
    update!(moderator_id: moderator_id, status: "ai_reviewed")
  end

  def notify_reporter!
    update!(notified_reporter: true)
    # Send notification to reporter
    Notification.create!(
      user: reporter,
      category: "moderation_update",
      message: "Your report has been reviewed.",
      metadata: { report_id: id, status: status }
    )
  end

  def notify_reported_user!
    update!(notified_reported_user: true)
    # Send notification to reported user
    Notification.create!(
      user: reported_user,
      category: "moderation_action",
      message: "Your content has been moderated.",
      metadata: { report_id: id, action_taken: action_taken }
    )
  end

  def content_preview
    case reportable
    when Claim
      reportable.body.truncate(200)
    when Reply
      reportable.body.truncate(200)
    when Debate
      reportable.description.truncate(200)
    else
      "Content not available"
    end
  end

  def content_title
    case reportable
    when Claim
      reportable.title
    when Reply
      "Reply to: #{reportable.claim.title}"
    when Debate
      reportable.title
    else
      "Unknown content"
    end
  end

  def reportable_url
    case reportable
    when Claim
      Rails.application.routes.url_helpers.debate_claim_url(reportable.debate, reportable)
    when Reply
      Rails.application.routes.url_helpers.debate_claim_url(reportable.claim.debate, reportable.claim)
    when Debate
      Rails.application.routes.url_helpers.debate_url(reportable)
    else
      "#"
    end
  rescue
    "#"
  end

  # ============================================
  # CLASS METHODS
  # ============================================

  def self.report_by_ai!(reportable, reported_user, reason, details = nil, confidence = 0.9)
    create!(
      reporter: User.ai_user,
      reported_user: reported_user,
      reportable: reportable,
      reason: reason,
      details: details,
      ai_confidence_score: confidence,
      ai_detected_reason: reason,
      status: "ai_reviewed"
    )
  end

  def self.report_by_user!(reporter, reportable, reason, details = nil)
    create!(
      reporter: reporter,
      reported_user: reportable.user,
      reportable: reportable,
      reason: reason,
      details: details,
      status: "pending"
    )
  end

  def analyze_with_ai!
    return if analyzed_by_ai?

    service = AiModerationService.new(self)
    result = service.analyze

    if result[:error].present?
      update!(
        ai_confidence_score: 0.5,
        ai_detected_reason: "Analysis failed",
        ai_suggested_action: "dismiss"
      )
      return
    end

    update!(
      ai_confidence_score: result[:confidence],
      ai_detected_reason: result[:explanation],
      ai_suggested_action: result[:recommended_action],
      status: "ai_reviewed"
    )

    # Auto-resolve if confidence is very high
    Rails.logger.info result
    if result[:confidence] >= 0.90 && result[:valid]
      auto_resolve!(result[:recommended_action])
    end

    result
  end

  def auto_resolve!(action)
    Rails.logger.info action
    case action
    when "resolve"
      resolve!("dismiss", User.ai_user.id, "Auto-dismissed by AI (confidence: #{ai_confidence_score * 100}%)")
    when "warn"
      resolve!("warn_user", User.ai_user.id, "Auto-warned by AI (confidence: #{ai_confidence_score * 100}%)")
      Notification.create!(
        user: reported_user,
        category: "moderation_action",
        message: "You have been warned for: #{reason}",
        metadata: { report_id: id, action: "warn_user", ai_confidence: ai_confidence_score }
      )
    when "suspend"
      days = 3
      resolve!("suspend_user", User.ai_user.id, "Auto-suspended by AI (confidence: #{ai_confidence_score * 100}%)")
      reported_user.update!(suspended_until: days.days.from_now)
      Notification.create!(
        user: reported_user,
        category: "moderation_action",
        message: "You have been suspended for #{days} days.",
        metadata: { report_id: id, action: "suspend_user", ai_confidence: ai_confidence_score }
      )
    when "ban"
      resolve!("ban_user", User.ai_user.id, "Auto-banned by AI (confidence: #{ai_confidence_score * 100}%)")
      reported_user.update!(banned: true)
      Notification.create!(
        user: reported_user,
        category: "moderation_action",
        message: "You have been permanently banned.",
        metadata: { report_id: id, action: "ban_user", ai_confidence: ai_confidence_score }
      )
    end

    notify_reporter!
  end

  def analyzed_by_ai?
    ai_confidence_score.present? || status == "ai_reviewed"
  end

  def self.pending_count
    ModerationReport.where(status: [ "pending", "ai_reviewed" ]).count
  end

  private

  def set_default_status
    self.status ||= "pending"
  end
end
