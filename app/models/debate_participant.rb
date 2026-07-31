class DebateParticipant < ApplicationRecord
  belongs_to :user
  belongs_to :debate

  validates :user_id, uniqueness: { scope: :debate_id, message: "already participating in this debate" }
  validates :user, presence: true
  validates :debate, presence: true
end
