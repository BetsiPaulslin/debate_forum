module DebateResult
  extend ActiveSupport::Concern

  def verdict_summary
    totals = final_votes.includes(:claim).each_with_object({ pro: 0, con: 0 }) do |vote, h|
      h[vote.claim.stance.to_sym] += FinalVote.scores[vote.score]
    end

    total = totals[:pro] + totals[:con]

    pro_pct = total.zero? ? 50 : (totals[:pro] * 100.0 / total).round
    con_pct = 100 - pro_pct

    result = {
      pro_score: totals[:pro],
      con_score: totals[:con],
      pro_percentage: pro_pct,
      con_percentage: con_pct,
      winner: totals[:pro] > totals[:con] ? :pro : :con,
      margin: (pro_pct - con_pct).abs,
      total_votes: final_votes.size,
      participants_count: participants.count,
      duration: total_duration_hours,
      community_verdict: verdict
    }
    result[:winner_percentage] = result["#{result[:winner]}_percentage".to_sym]
    result
  end

  def top_pro_claim
    claims
      .pro
      .left_joins(:final_votes)
      .group(:id)
      .order(Arel.sql("COALESCE(SUM(final_votes.score), 0) DESC"))
      .first
  end

  def top_con_claim
    claims
      .con
      .left_joins(:final_votes)
      .group(:id)
      .order(Arel.sql("COALESCE(SUM(final_votes.score), 0) DESC"))
      .first
  end

  def verdict_claims
  [ top_pro_claim, top_con_claim ]
    .compact
    .sort_by { |claim| -claim.total_score }
  end

  def top_contributors(limit = 3)
    select_sql = ActiveRecord::Base.send(
      :sanitize_sql_array,
      [
        <<~SQL.squish,
          users.*,
          COALESCE(SUM(final_votes.score), 0) AS contribution_score,
          COUNT(final_votes.id) FILTER (WHERE final_votes.score = ?) AS excellent_ratings,
          COUNT(final_votes.id) FILTER (WHERE final_votes.score = ?) AS good_ratings,
          COUNT(DISTINCT claims.id) AS claims_count
        SQL
        FinalVote.scores[:excellent],
        FinalVote.scores[:good]
      ]
    )
  User
    .joins(:claims)
    .left_joins(claims: :final_votes)
    .where(claims: { debate_id: id })
    .select(select_sql)
    .group("users.id")
    .order(Arel.sql("contribution_score DESC"))
    .limit(limit)
  end

  def rating_breakdown
    counts = FinalVote
              .joins(:claim)
              .where(claims: { debate_id: id })
              .where.not(score: FinalVote.scores[:neutral])
              .group(:score)
              .count

    total = counts.values.sum

    {
      excellent: rating_data(counts, :excellent, total),
      good: rating_data(counts, :good, total),
      moderate: rating_data(counts, :moderate, total),
      weak: rating_data(counts, :weak, total)
    }
  end

  private

  def rating_data(counts, rating, total)
    count = counts.with_indifferent_access[rating] || 0
    {
      count: count,
      percentage: total.zero? ? 0 : ((count.to_f / total) * 100).round
    }
  end
end
