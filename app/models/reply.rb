class Reply < ApplicationRecord
  # Associations
  belongs_to :claim
  belongs_to :user
  belongs_to :parent, class_name: "Reply", optional: true


  has_many :replies, class_name: "Reply", foreign_key: :parent_id, dependent: :destroy
  has_many :moderation_reports, as: :reportable

  delegate :debate, to: :claim
  delegate :title, to: :claim, prefix: true

  # Validations
  validates :body, presence: true

  # Scopes
  scope :root_replies, -> { where(parent_id: nil) }
  scope :nested_replies, -> { where.not(parent_id: nil) }
  scope :ordered_by_votes, -> { order(vote_value: :desc, created_at: :asc) }

  # Instance Methods
  def root?
    parent_id.nil?
  end

  def reply?
    parent_id.present?
  end

  def reply_count
    replies.count
  end

  def total_votes
    vote_value
  end

  def stance_badge_class
    return "" unless stance.present?

    case stance
    when "pro"
      "border-green-400/40 text-green-300 bg-green-400/10"
    when "con"
      "border-red-400/40 text-red-300 bg-red-400/10"
    else
      "border-gray-400/40 text-gray-300 bg-gray-400/10"
    end
  end

  def stance_label
    stance.to_s.capitalize if stance.present?
  end

  def nested_replies
    replies.includes(:user, :replies).ordered_by_votes
  end

  def is_reported?
    moderation_reports.where(status: "resolved", action_taken: [ "ban_user", "suspend_user", "warn_user" ]).present?
  end
end
