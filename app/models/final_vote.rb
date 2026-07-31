class FinalVote < ApplicationRecord
  belongs_to :user
  belongs_to :claim

  after_save :update_user_stats
  after_destroy :update_user_stats

  enum :score, {
    neutral: 0,
    weak: 1,
    moderate: 2,
    good: 3,
    excellent: 4
  }, validate: true

  validates :user_id, uniqueness: { scope: :claim_id }
  validate :debate_in_voting_phase

  private

  def debate_in_voting_phase
    return if claim&.debate&.voting?

    errors.add(:base, "Final voting is only allowed during the voting phase")
  end

  def update_user_stats
    UserStatsService.new(claim.user).calculate_and_save! if claim.present?
  end
end
