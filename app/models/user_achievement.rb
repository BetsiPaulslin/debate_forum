# app/models/achievement.rb

class UserAchievement < ApplicationRecord
  belongs_to :user

  validates :name, presence: true
  validates :category, presence: true
  validates :unlocked_at, presence: true

  scope :by_category, ->(category) { where(category: category) }
  scope :recent, -> { order(unlocked_at: :desc) }

  CATEGORIES = {
    winning_argument: "winning_argument",
    community_favorite: "community_favorite",
    accepted_rebuttal: "accepted_rebuttal",
    moderator_highlight: "moderator_highlight",
    debate_master: "debate_master",
    prolific_contributor: "prolific_contributor"
  }.freeze

  def self.unlock!(user, category, metadata = {})
    return if user.user_achievements.exists?(category: category)

    create!(
      user: user,
      category: category,
      name: achievement_name(category),
      description: achievement_description(category),
      metadata: metadata,
      unlocked_at: Time.current
    )
  end

  def self.achievement_name(category)
    {
      "winning_argument" => "🏆 Winning Argument",
      "community_favorite" => "★ Community Favorite",
      "accepted_rebuttal" => "✓ Accepted Rebuttal",
      "moderator_highlight" => "✦ Moderator Highlight",
      "debate_master" => "👑 Debate Master",
      "prolific_contributor" => "📝 Prolific Contributor"
    }[category] || category.humanize
  end

  def self.achievement_description(category)
    {
      "winning_argument" => "Your argument prevailed in a debate",
      "community_favorite" => "Your argument was rated top by the community",
      "accepted_rebuttal" => "Successfully countered an opposing claim",
      "moderator_highlight" => "Recognized by moderators for quality",
      "debate_master" => "Participated in 50+ debates",
      "prolific_contributor" => "Submitted 20+ claims"
    }[category] || "Achievement unlocked"
  end
end
