module DebatesHelper
  def debate_duration(debate)
    distance_of_time_in_words(debate.starts_at, debate.voting_ends_at)
  end

  def debate_starts_in(debate)
    "Starts in #{distance_of_time_in_words(Time.now, debate.starts_at)}"
  end

  def filter_params
    {
      category: params[:category],
      phase: params[:phase],
      search: params[:search],
      sort_by: params[:sort_by],
      tag: params[:tag]
    }.compact
  end

  def verdict_winner(debate)
    verdict = debate.verdict_summary
    winner = verdict[:winner].to_s.capitalize
    if winner == "Pro"
      "#{winner} #{verdict[:pro_percentage]}%"
    else
      "#{winner} #{verdict[:con_percentage]}%"
    end
  end
end
