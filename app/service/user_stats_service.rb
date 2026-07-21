# app/services/user_stats_service.rb

class UserStatsService
  def initialize(user)
    @user = user
  end

  def calculate_and_save!
    stats_data = calculate_stats
    save_stats(stats_data)
    check_achievements
    stats_data
  end

  def calculate_stats
    {
      reputation: reputation,
      rank: calculate_rank,
      claims_count: claims_count,
      wins_count: wins_count,
      avg_rating: avg_rating,
      debates_count: debates_count,
      debates_participated: debates_participated,
      community_favorites: community_favorites_count,
      accepted_rebuttals: accepted_rebuttals_count,
      moderator_highlights: moderator_highlights_count,
      preferred_stance: preferred_stance,
      strongest_category: strongest_category,
      awards: awards
    }
  end

  private

  def save_stats(stats)
    stat = @user.user_stat || @user.build_user_stat
    stat.update!(
      reputation: stats[:reputation],
      rank: stats[:rank],
      claims_count: stats[:claims_count],
      wins_count: stats[:wins_count],
      avg_rating: stats[:avg_rating],
      debates_count: stats[:debates_count],
      debates_participated: stats[:debates_participated],
      community_favorites: stats[:community_favorites],
      accepted_rebuttals: stats[:accepted_rebuttals],
      moderator_highlights: stats[:moderator_highlights],
      preferred_stance: stats[:preferred_stance],
      strongest_category: stats[:strongest_category],
      awards: stats[:awards],
      last_calculated_at: Time.current
    )

    # Update rank for all users
    update_all_ranks
  end

  def update_all_ranks
    ranks = UserStat.order(reputation: :desc).pluck(:id)
    ranks.each_with_index do |id, index|
      UserStat.find(id).update_column(:rank, index + 1)
    end
  end

  def check_achievements
    # Check each achievement category
    UserAchievement.unlock!(@user, "winning_argument") if wins_count >= 1
    UserAchievement.unlock!(@user, "community_favorite") if community_favorites_count >= 1
    UserAchievement.unlock!(@user, "accepted_rebuttal") if accepted_rebuttals_count >= 1
    UserAchievement.unlock!(@user, "moderator_highlight") if moderator_highlights_count >= 1
    UserAchievement.unlock!(@user, "debate_master") if debates_participated >= 50
    UserAchievement.unlock!(@user, "prolific_contributor") if claims_count >= 20
  end

  # Calculation methods
  def reputation
    claim_score_total + (wins_count * 10)
  end

  def calculate_rank
    UserStat.count.zero? ? 1 : UserStat.order(reputation: :desc).pluck(:id).index(@user.id).to_i + 1
  rescue
    1
  end

  def wins_count
    Claim.joins(:debate)
         .where(claims: { user_id: @user.id })
         .where(debates: { phase: "verdict" })
         .count
  end

  def claim_score_total
    Claim.joins(:final_votes)
         .where(claims: { user_id: @user.id })
         .sum("final_votes.score")
  end

  def avg_rating
    avg = Claim.joins(:final_votes)
               .where(claims: { user_id: @user.id })
               .average("final_votes.score")
    avg.to_f.round(1)
  end

  def claims_count
    @user.claims.count
  end

  def debates_count
    @user.debates.count
  end

  def debates_participated
    @user.debate_participants.count
  end

  def community_favorites_count
    @user.claims
         .joins(:discussion_votes)
         .group("claims.id")
         .having("COUNT(discussion_votes.id) >= ?", 10)
         .count
         .size
  end

  def accepted_rebuttals_count
    @user.claims.where(stance: "con").count
  end

  def moderator_highlights_count
    @user.claims
         .joins(:discussion_votes)
         .group("claims.id")
         .having("COUNT(discussion_votes.id) >= ?", 20)
         .count
         .size
  end

  def awards
    {
      winning_arguments: wins_count,
      community_favorites: community_favorites_count,
      accepted_rebuttals: accepted_rebuttals_count,
      moderator_highlights: moderator_highlights_count
    }
  end

  def preferred_stance
    pro_count = @user.claims.where(stance: "pro").count
    con_count = @user.claims.where(stance: "con").count
    return "Balanced" if pro_count == con_count && pro_count > 0
    return "No stance" if pro_count == 0 && con_count == 0
    pro_count > con_count ? "Pro" : "Con"
  end

  def strongest_category
    category = @user.claims
                    .joins(debate: :category)
                    .group("categories.name")
                    .count
                    .sort_by { |_, count| -count }
                    .first
    category&.first || "General"
  end
end
