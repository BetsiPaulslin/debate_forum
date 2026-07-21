module DiscussionVotesHelper
  def user_vote_class(claim, user)
    vote = claim.user_vote_value(user)
    return "" if vote == 0
    vote == 1 ? "text-gold" : "text-red-400"
  end

  def user_vote_icon(claim, user, direction)
    vote = claim.user_vote_value(user)
    return "" if vote == 0
    return "text-gold" if vote == 1 && direction == "up"
    return "text-red-400" if vote == -1 && direction == "down"
    ""
  end
end
