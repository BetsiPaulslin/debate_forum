class User < ApplicationRecord
  include UserDebateStats
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable


  has_one_attached :avatar
  has_many :debate_participants, dependent: :destroy
  has_many :debates, through: :debate_participants, source: :debate

  has_many :discussion_votes, dependent: :destroy
  has_many :final_votes, dependent: :destroy
  has_many :claims
  has_many :replies

  has_one :user_stat, dependent: :destroy
  has_many :user_achievements, dependent: :destroy

  after_create :create_user_stat

  def create_user_stat
    build_user_stat.save
  end

  def stats
    user_stat || UserStatsService.new(self).calculate_and_save!
  end

  def reputation
    stats&.reputation || 0
  end

  def rank
    stats&.rank || 0
  end

  def has_achievement?(category)
    user_achievements.exists?(category: category)
  end

  def display_name
    [ first_name, last_name ].join(" ")
  end

  def participating_in?(debate)
    debate_participants.exists?(debate: debate)
  end

  def has_joined_debate?(debate)
    participating_in?(debate)
  end

  def active_debates
    debates.joins(:debate_participants).where(debate_participants: { user: self })
  end

  def pending_debate_actions
    # Get debates where user needs to reply or vote
    notifications.unread.pending_actions.map(&:notifiable).compact.uniq
  end

  def self.ai_user
    find_by(system_user: true)
  end

  def ai?
    system_user
  end

  def human?
    !system_user
  end
end
