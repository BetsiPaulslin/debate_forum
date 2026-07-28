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

  validate :password_complexity, if: -> { password.present? }
  validate :password_length_custom, if: -> { password.present? }
  validate :validate_interests_count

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

  def suspended?
    suspended_until.present? && suspended_until > Time.current
  end

  def banned?
    banned == true
  end

  def active?
    !banned? && !suspended?
  end

  private

  def password_complexity
    return if password.blank?

    errors.add(:password, "must contain at least one uppercase letter") unless password.match?(/[A-Z]/)
    errors.add(:password, "must contain at least one number") unless password.match?(/\d/)
    errors.add(:password, "must contain at least one special character") unless password.match?(/[!@#$%^&*(),.?":{}|<>]/)
  end

  def password_length_custom
    return if password.blank?

    if password.length < 8
      errors.add(:password, "must be at least 8 characters long")
    end
  end

  def validate_interests_count
    if interests.blank?
      errors.add(:interests, "must be selected")
    elsif interests.count < 3
      errors.add(:interests, "must select at least 3 interests (you selected #{interests.count})")
    end
  end
end
