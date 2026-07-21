class UserStat < ApplicationRecord
  belongs_to :user

  validates :user_id, uniqueness: true

  # Scopes
  scope :top_reputation, -> { order(reputation: :desc) }

  # Instance methods
  def update_rank!
    ranks = UserStat.order(reputation: :desc).pluck(:id)
    update_column(:rank, ranks.index(id) + 1)
  end

  def refresh!
    UserStatsService.new(user).calculate_and_save!
  end
end
