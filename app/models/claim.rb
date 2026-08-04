class Claim < ApplicationRecord
  belongs_to :user
  belongs_to :debate

  has_many :discussion_votes, dependent: :destroy
  has_many :final_votes, dependent: :destroy
  has_many :replies, dependent: :destroy
  has_many :moderation_reports, as: :reportable

  after_save :update_user_stats
  after_destroy :update_user_stats

  enum :stance, {
    pro: "pro",
    con: "con"
  }, validate: true

  validates :title, :body, presence: true

  scope :ordered_by_votes, -> {
  left_joins(:discussion_votes)
    .group(:id)
    .order(Arel.sql("COALESCE(SUM(discussion_votes.vote_value), 0) DESC"))
  }

  def discussion_score
    discussion_votes.sum(:value)
  end

  def total_discussion_votes
    discussion_votes.sum { |v| v.up? ? 1 : -1 }
  end

  def user_vote(user)
    discussion_votes.find_by(user: user)
  end

  def user_vote_value(user)
    vote = user_vote(user)
    return 0 unless vote
    vote.up? ? 1 : -1
  end

  def upvotes_count
    discussion_votes.up.count
  end

  def downvotes_count
    discussion_votes.down.count
  end

  # Total score used to rank claims
  def total_score
    final_votes.sum(:score)
  end

  def reply_count
    replies.count
  end

  def nested_replies
    replies.includes(:user, :replies).where(parent_id: nil).ordered_by_votes
  end

  # Number of users who actually rated the claim
  # Neutral votes are ignored
  def ratings_count
    final_votes.where.not(score: :neutral).count
  end

  # Average rating (0.0 - 4.0)
  # Neutral votes are ignored
  def average_rating
    return 0.0 if ratings_count.zero?

    final_votes.where.not(score: :neutral).average(:score).to_f.round(2)
  end

  # Convert average (0-4) to 5-star display
  def star_rating
    return 0.0 if ratings_count.zero?

    ((average_rating / 4.0) * 5).round(1)
  end

  # Unicode star display
  def stars
    filled = star_rating.round
    "#{"★" * filled}#{"☆" * (5 - filled)}"
  end

  # Percentage of excellent ratings
  def excellent_percentage
    return 0 if ratings_count.zero?

    ((final_votes.excellent.count.to_f / ratings_count) * 100).round
  end

  def is_reported?
    moderation_reports.where(status: "resolved", action_taken: [ "ban_user", "suspend_user", "warn_user" ]).present?
  end

  private

  def update_user_stats
    UserStatsService.new(user).calculate_and_save! if user.present?
  end
end
