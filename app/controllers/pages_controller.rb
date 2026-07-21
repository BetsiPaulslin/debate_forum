class PagesController < ApplicationController
  def about
     @stats = {
      total_debates: Debate.count,
      total_users: User.count,
      total_claims: Claim.count,
      total_verdicts: Debate.where(phase: "verdict").count,
      total_participants: DebateParticipant.distinct.count(:user_id),
      total_replies: Reply.count
    }

    @featured_debates = Debate.where(phase: "verdict").order(created_at: :desc).limit(3)
    @top_contributors = User.joins(:claims)
                            .group(:id)
                            .order("COUNT(claims.id) DESC")
                            .limit(5)
  end

  def guidelines; end

  def terms; end

  def privacy; end

  def help; end
end
