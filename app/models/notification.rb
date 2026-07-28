# app/models/notification.rb

class Notification < ApplicationRecord
  # Enums
  enum :category, {
    debate_invitation: "debate_invitation",
    reply: "reply",
    mention: "mention",
    voting_phase: "voting_phase",
    verdict_announcement: "verdict_announcement",
    moderator_announcement: "moderator_announcement",
    pending_reply: "pending_reply",
    pending_vote: "pending_vote",
    # Moderation Categories
    moderation_action: "moderation_action",
    moderation_update: "moderation_update",
    moderation_auto_resolve: "moderation_auto_resolve"
  }

  enum :priority, {
    low: 0,
    medium: 1,
    high: 2
  }, default: :medium

  # Associations
  belongs_to :user
  belongs_to :triggered_by, class_name: "User", optional: true
  belongs_to :notifiable, polymorphic: true, optional: true

  # Validations
  validates :category, presence: true
  validates :message, presence: true

  # Scopes
  scope :unread, -> { where(read_at: nil) }
  scope :read, -> { where.not(read_at: nil) }
  scope :by_category, ->(category) { where(category: category) }
  scope :recent, -> { order(created_at: :desc) }
  scope :pending_actions, -> { where(category: [ "pending_reply", "pending_vote" ]) }
  scope :action_needed, -> { unread.pending_actions.recent }

  # Instance methods
  def read?
    read_at.present?
  end

  def mark_as_read!
    update(read_at: Time.current)
  end

  def mark_as_unread!
    update(read_at: nil)
  end

  # For Continue Your Debates component
  def actionable?
    return false if read?
    return false unless notifiable.is_a?(Debate)

    case category
    when "pending_reply"
      notifiable.discussion_phase? && !notifiable.user_has_replied?(user)
    when "pending_vote"
      notifiable.voting_phase? && !notifiable.user_has_voted?(user)
    else
      true
    end
  end

  def pending_action?
    [ "pending_reply", "pending_vote" ].include?(category)
  end

  def action_type
    return "reply" if category == "pending_reply"
    "vote" if category == "pending_vote"
  end

  # UI helpers
  def badge_label
    case category
    when "pending_reply" then "Discussion"
    when "pending_vote" then "Voting"
    when "verdict_announcement" then "Verdict"
    when "voting_phase" then "Voting"
    when "debate_invitation" then "Invitation"
    else nil
    end
  end

  def icon_name
    case category
    when "pending_reply" then "chat-bubble-oval-left-ellipsis"
    when "pending_vote" then "hand-thumb-up"
    when "verdict_announcement" then "document-text"
    when "voting_phase" then "check-circle"
    when "debate_invitation" then "user-plus"
    when "reply" then "chat-bubble-left"
    when "mention" then "at-symbol"
    else "bell"
    end
  end

  def time_remaining
    return nil unless notifiable.is_a?(Debate)

    case category
    when "pending_reply"
      notifiable.discussion_time_remaining
    when "pending_vote"
      notifiable.voting_time_remaining
    end
  end

  def pending_text
    case category
    when "pending_reply"
      "Your reply is pending"
    when "pending_vote"
      "You haven't voted yet"
    else
      nil
    end
  end

  private

  def pending_action_requires_debate
    if pending_action? && !notifiable.is_a?(Debate)
      errors.add(:notifiable, "must be a Debate for pending actions")
    end
  end
end
