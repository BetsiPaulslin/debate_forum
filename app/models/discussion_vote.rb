class DiscussionVote < ApplicationRecord
  belongs_to :user
  belongs_to :claim

  enum :vote_value, {
    down: -1,
    up: 1
  }

  validates :user_id, uniqueness: { scope: :claim_id }, unless: :vote_value_changed?
  validate :debate_in_discussion_phase

  private

  def debate_in_discussion_phase
    return if claim.debate.discussion?

    errors.add(:base, "Discussion voting is only allowed during the discussion phase")
  end
end
