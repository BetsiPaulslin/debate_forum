# app/models/debate.rb
class Debate < ApplicationRecord
  include DebateResult
  extend FriendlyId
  friendly_id :slug_candidates, use: [ :slugged, :finders ]

  belongs_to :category
  belongs_to :created_by, class_name: "User"
  has_many :claims, dependent: :destroy
  has_many :replies, through: :claims
  has_many :final_votes, through: :claims
  has_many :debate_participants, dependent: :destroy
  has_many :participants, through: :debate_participants, source: :user
  has_many :debate_transitions, dependent: :destroy

  after_save :clear_trending_cache
  after_destroy :clear_trending_cache

  scope :with_tag, ->(tag) { where("? = ANY(tags)", tag) }

  enum :phase, {
    upcoming: "upcoming",
    discussion: "discussion",
    voting: "voting",
    verdict: "verdict",
    archived: "archived"
  }

  # Phase constants
  PHASES = phases.keys.freeze

  DURATION_PRESETS = {
    "Quick" => { discussion: 2, voting: 2 },
    "Daily" => { discussion: 12, voting: 12 },
    "Standard" => { discussion: 24, voting: 24 },
    "Extended" => { discussion: 48, voting: 72 },
    "Long" => { discussion: 168, voting: 168 }
  }.freeze

  validates :title, presence: true
  validates :description, presence: true
  validates :starts_at, presence: true
  validates :discussion_duration, :voting_duration,
            presence: true,
            numericality: { greater_than: 0, less_than_or_equal_to: 168 }  # Max 7 days
  validates :category, presence: true
  validates :created_by, presence: true
  validates :phase, presence: true, inclusion: { in: PHASES }

  # Scopes
  scope :active, -> { where(phase: [ "discussion", "voting" ]) }
  scope :upcoming_debates, -> { where(phase: "upcoming").order(starts_at: :asc) }
  scope :ordered_by_phase, -> {
    order(
      Arel.sql("CASE phase
        WHEN 'upcoming' THEN 0
        WHEN 'discussion' THEN 1
        WHEN 'voting' THEN 2
        WHEN 'verdict' THEN 3
        WHEN 'archived' THEN 4
      END")
    )
  }
  scope :by_category, ->(category_id) { where(category_id: category_id) }
  scope :by_category_slug, ->(slug) { joins(:category).where(categories: { slug: slug }) }

  # Computed attributes
  def discussion_starts_at
    starts_at
  end

  def discussion_ends_at
    starts_at + discussion_duration.hours
  end

  def voting_starts_at
    discussion_ends_at
  end

  def voting_ends_at
    voting_starts_at + voting_duration.hours
  end

  def verdict_at
    voting_ends_at
  end

  def archive_at
    verdict_at + 1.day
  end

  def total_votes
    final_votes.count
  end

  def claim_count
    claims.count
  end

  def phase_index
    PHASES.index(phase) || 0
  end

  def phase_after?(other_phase)
    phase_index > phase_index_for(other_phase)
  end

  def phase_before?(other_phase)
    phase_index < phase_index_for(other_phase)
  end

  def phase_at_or_after?(other_phase)
    phase_index >= phase_index_for(other_phase)
  end

  def phase_before_or_at?(other_phase)
    phase_index <= phase_index_for(other_phase)
  end

  # Phase management
  def transition_to_next_phase!
    current_index = PHASES.index(phase)
    next_phase = PHASES[current_index + 1]

    if next_phase.present?
      update!(phase: next_phase)
    end
  end

  def transition_to_phase!(new_phase)
    raise ArgumentError, "Invalid phase: #{new_phase}" unless PHASES.include?(new_phase)
    update!(phase: new_phase)
  end

  def update_phase_based_on_time!
    return if archived?

    if starts_at > Time.current && upcoming?
      # Stay in upcoming
    elsif starts_at <= Time.current && discussion_ends_at > Time.current
      update!(phase: "discussion") unless discussion?
    elsif discussion_ends_at <= Time.current && voting_ends_at > Time.current
      update!(phase: "voting") unless voting?
    elsif voting_ends_at <= Time.current && !verdict? && !archived?
      update!(phase: "verdict")
    end
  end

  # Duration metods
  def self.duration_presets
    DURATION_PRESETS
  end

  def total_duration_hours
    discussion_duration + voting_duration
  end

  def total_duration_days
    total_duration_hours / 24.0
  end

  def discussion_time_remaining
    return nil unless discussion?

    end_time = starts_at + discussion_duration.hours
    remaining = (end_time - Time.current).to_i

    return "Expired" if remaining <= 0

    format_time_remaining(remaining)
  end

  def voting_time_remaining
    return nil unless voting?

    end_time = starts_at + discussion_duration.hours + voting_duration.hours
    remaining = (end_time - Time.current).to_i

    return "Expired" if remaining <= 0

    format_time_remaining(remaining)
  end

  def user_has_replied?(user)
    claims.where(user: user).exists?
  end

  def user_has_voted?(user)
    final_votes.joins(:claim).where(claims: { debate_id: id }, user: user).exists?
  end

  def participant_count
    debate_participants.count
  end

  def user_participating?(user)
    debate_participants.exists?(user: user)
  end

  def slug_candidates
    [
      :title,
      [ :title, :id ]
    ]
  end

  def final_votes_for_user(user)
    final_votes.where(user: user)
  end

  private

  def format_time_remaining(seconds)
    days = seconds / 86400
    hours = (seconds % 86400) / 3600

    if days > 0
      "#{days}d #{hours}h remaining"
    elsif hours > 0
      "#{hours}h remaining"
    else
      "Less than 1 hour remaining"
    end
  end

  # Callback to update phase on create if starts_at is in the past
  after_create :update_phase_based_on_time!

  def phase_index_for(other_phase)
    PHASES.index(other_phase.to_s) ||
      raise(ArgumentError, "Unknown phase: #{other_phase.inspect}")
  end

  def clear_trending_cache
    Rails.cache.delete("trending_tags")
  end
end
