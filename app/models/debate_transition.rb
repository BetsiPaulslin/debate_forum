class DebateTransition < ApplicationRecord
  # Enums
  enum :event_type, {
    new_debate: "new_debate",
    discussion_started: "discussion_started",
    voting_opened: "voting_opened",
    verdict_published: "verdict_published",
    debate_updated: "debate_updated",
    new_claim: "new_claim",
    achievement_unlocked: "achievement_unlocked"
  }

  # Associations
  belongs_to :debate
  belongs_to :actor, class_name: "User", optional: true

  # Validations
  validates :event_type, presence: true
  validates :title, presence: true

  # Scopes
  scope :recent, -> { order(created_at: :desc) }
  scope :by_event_type, ->(type) { where(event_type: type) }
  scope :last_24_hours, -> { where(created_at: 24.hours.ago..Time.current) }
  scope :this_week, -> { where(created_at: Time.current.beginning_of_week..Time.current.end_of_week) }

  # UI Helpers
  def icon_name
    case event_type
    when "new_debate", "discussion_started" then "speaker-wave"
    when "voting_opened" then "hand-thumb-up"
    when "verdict_published" then "star"
    when "debate_updated" then "arrow-path"
    when "new_claim" then "document-plus"
    when "achievement_unlocked" then "trophy"
    else "bell"
    end
  end

  def badge_label
    case event_type
    when "new_debate", "discussion_started" then "New"
    when "voting_opened" then "Voting"
    when "verdict_published" then "Verdict"
    when "debate_updated" then "Updated"
    when "new_claim" then "Claim"
    when "achievement_unlocked" then "Achievement"
    else nil
    end
  end

  def display_title
    case event_type
    when "new_debate"
      "New debate published"
    when "discussion_started"
      "Discussion started"
    when "voting_opened"
      "Voting opened"
    when "verdict_published"
      "Verdict published"
    when "debate_updated"
      "Debate updated"
    when "new_claim"
      "New claim added"
    when "achievement_unlocked"
      "Achievement unlocked"
    else
      event_type.humanize
    end
  end

  def display_subtitle
    case event_type
    when "new_debate", "discussion_started", "debate_updated", "new_claim"
      debate&.title
    when "voting_opened"
      "Voting now open for \"#{debate&.title}\""
    when "verdict_published"
      "Winner announced for \"#{debate&.title}\""
    when "achievement_unlocked"
      title
    else
      debate&.title
    end
  end

  def display_preview
    case event_type
    when "new_claim"
      "By #{actor&.username || 'Unknown'}"
    when "achievement_unlocked"
      "🏆 #{title} - #{actor&.username || 'Unknown'}"
    when "verdict_published"
      "Winner: #{metadata['winning_claim_title'] || 'Unknown'}"
    else
      preview
    end
  end

  def group_date
    case created_at.to_date
    when Date.current
      "Today"
    when Date.yesterday
      "Yesterday"
    when Date.current.beginning_of_week..Date.current.end_of_week
      created_at.strftime("%A")
    else
      "Last Week"
    end
  end
end
