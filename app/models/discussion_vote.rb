class DiscussionVote < ApplicationRecord
  belongs_to :user
  belongs_to :claim

  enum :vote_value, {
    down: -1,
    up: 1
  }, validate: true

  validates :user, uniqueness: { scope: :claim, message: "can only vote once per claim" }, on: :create
  validate :debate_in_discussion_phase, on: [ :create, :update ], if: :vote_value_changed?

  private

  def debate_in_discussion_phase
    return if claim.debate.discussion?

    errors.add(:base, "Discussion voting is only allowed during the discussion phase")
  end
end
