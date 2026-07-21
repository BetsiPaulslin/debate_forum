class UserActivity < ApplicationRecord
  # Enums
  enum :activity_type, {
    reply: "reply",
    claim_submitted: "claim_submitted",
    vote_cast: "vote_cast",
    debate_won: "debate_won",
    claim_won: "claim_won",
    debate_created: "debate_created",
    debate_destroyed: "debate_destroyed",
    achievement: "achievement",
    debate_joined: "debate_joined"
  }

  # Associations
  belongs_to :user
  belongs_to :source, polymorphic: true, optional: true  # claim, debate, vote, etc.

  # Validations
  validates :activity_type, presence: true
  validates :title, presence: true

  # Scopes
  scope :recent, -> { order(created_at: :desc) }
  scope :by_type, ->(type) { where(activity_type: type) }
  scope :today, -> { where(created_at: Time.current.beginning_of_day..Time.current.end_of_day) }
  scope :yesterday, -> { where(created_at: 1.day.ago.beginning_of_day..1.day.ago.end_of_day) }
  scope :this_week, -> { where(created_at: Time.current.beginning_of_week..Time.current.end_of_week) }
  scope :for_user, ->(user) { where(user: user) }

  # UI Helpers
  # app/models/user_activity.rb

  def display_text
    case activity_type
    when "reply"
      "You replied to a counterargument in \"#{source&.debate&.title || title}\""
    when "claim_submitted"
      "You submitted a claim in \"#{source&.debate&.title || title}\""
    when "vote_cast"
      "You voted in \"#{source&.debate&.title || title}\""
    when "debate_won"
      "Verdict published for \"#{source&.title || title}\""
    when "claim_won"
      "Your claim won in \"#{source&.debate&.title || title}\""
    when "debate_created"
      "You created debate \"#{source&.title || title}\""
    when "debate_destroyed"
      "You deleted debate \"#{title}\""
    when "achievement"
      "#{title}"
    when "debate_joined"
      "You joined \"#{source&.title || title}\""
    when "voting_phase"
      "Debate entered Voting: \"#{source&.title || title}\""
    when "trending"
      "\"#{source&.title || title}\" is now trending with #{metadata['participant_count']} participants"
    else
      title
    end
  end

  def icon_name
    case activity_type
    when "reply" then "chat-bubble-oval-left-ellipsis"
    when "claim_submitted" then "document-text"
    when "vote_cast" then "hand-thumb-up"
    when "debate_won", "claim_won" then "trophy"
    when "debate_created" then "plus-circle"
    when "debate_destroyed" then "trash"
    when "achievement" then "star"
    when "debate_joined" then "user-plus"
    when "voting_phase" then "clock"
    when "trending" then "fire"
    else "bell"
    end
  end

  def group_date
    case created_at.to_date
    when Date.current
      "Today"
    when Date.yesterday
      "Yesterday"
    when Date.current.beginning_of_week..Date.current.end_of_week
      created_at.strftime("%A")  # "Monday", "Tuesday", etc.
    else
      "Last Week"
    end
  end
end
