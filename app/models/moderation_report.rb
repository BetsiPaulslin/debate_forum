# app/models/moderation_report.rb

class ModerationReport < ApplicationRecord
  # ============================================
  # Enums
  # ============================================

  enum :status, {
    pending: "pending",
    ai_reviewed: "ai_reviewed",
    resolved: "resolved",
    dismissed: "dismissed"
  }

  enum :action_taken, {
    delete_content: "delete_content",
    warn_user: "warn_user",
    suspend_user: "suspend_user",
    ban_user: "ban_user",
    none: "none"
  }

  enum :reason, {
    harassment: "harassment",
    personal_attack: "personal_attack",
    spam: "spam",
    toxic_language: "toxic_language",
    misinformation: "misinformation",
    inappropriate: "inappropriate",
    other: "other"
  }

  # ============================================
  # Associations
  # ============================================

  belongs_to :reporter, class_name: "User"
  belongs_to :moderator, class_name: "User", optional: true
  belongs_to :reported_user, class_name: "User"
  belongs_to :reportable, polymorphic: true

  # ============================================
  # Validations
  # ============================================

  validates :reason, presence: true
  validates :status, presence: true
  validates :reporter_id, presence: true
  validates :reported_user_id, presence: true

  validates :ai_confidence_score,
            numericality: { greater_than_or_equal_to: 0, less_than_or_equal_to: 1, allow_nil: true }
  validates :ai_confidence_action,
            numericality: { greater_than_or_equal_to: 0, less_than_or_equal_to: 1, allow_nil: true }

  # ============================================
  # Scopes
  # ============================================

  scope :pending_reports, -> { where(status: "pending") }
  scope :resolved_reports, -> { where(status: [ "resolved", "dismissed" ]) }
  scope :ai_reported, -> { where(reporter_id: User.ai_user) }
  scope :human_reported, -> { where.not(reporter_id: User.ai_user) }
  scope :ai_resolved, -> { where(moderator_id: User.ai_user) }
  scope :human_resolved, -> { where.not(moderator_id: User.ai_user) }

  # ============================================
  # Callbacks
  # ============================================

  before_validation :set_default_status, on: :create

  # ============================================
  # Instance Methods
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
    resolved_by_ai? && action_taken.present?
  end

  def needs_human_review?
    status == "pending" || (status == "ai_reviewed" && ai_confidence_action.to_f < 0.85)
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

  def dismiss!(moderator_id = nil, notes = nil)
    update!(
      moderator_id: moderator_id,
      status: "dismissed",
      resolution_notes: notes,
      resolved_at: Time.current
    )
  end

  private

  def set_default_status
    self.status ||= "pending"
  end
end
