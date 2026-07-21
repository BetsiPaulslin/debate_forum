# app/models/concerns/user_debate_stats.rb
module UserDebateStats
  extend ActiveSupport::Concern

  def contribution_for(debate)
    claims = self.claims.where(debate: debate)

    votes = FinalVote.joins(:claim)
                     .where(claims: { user_id: id, debate_id: debate.id })

    counts = votes.group(:score).count

    total_ratings = counts.values.sum

    {
      claims_count: claims.count,
      total_ratings: total_ratings,
      excellent: counts["excellent"] || 0,
      good: counts["good"] || 0,
      moderate: counts["moderate"] || 0,
      weak: counts["weak"] || 0,
      contribution_score: votes.sum(:score)
    }
  end
end
