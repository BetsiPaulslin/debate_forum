class DebatePhaseTransitionJob < ApplicationJob
  queue_as :default

  def perform(debate_id)
    debate = Debate.find(debate_id)

    case debate.phase
    when "upcoming"
      transition_to_discussion(debate)
    when "discussion"
      transition_to_voting(debate)
    when "voting"
      transition_to_verdict(debate)
    end
  end

  private

  def transition_to_discussion(debate)
    return unless debate.upcoming? && debate.starts_at <= Time.current

    debate.update!(phase: "discussion")

    # Record community activity
    DebateTransitionService.record_discussion_started(debate, debate.created_by)

    # Create pending reply notifications for all participants
    debate.debate_participants.each do |participant|
      next if participant.user == debate.created_by

      Notification.create!(
        user: participant.user,
        category: "pending_reply",
        notifiable: debate,
        triggered_by: debate.created_by,
        message: "You haven't replied to \"#{debate.title}\" yet",
        metadata: { debate_title: debate.title, phase: "discussion" }
      )
    end
  end

  def transition_to_voting(debate)
    return unless debate.discussion? && debate.discussion_ended?

    debate.update!(phase: "voting")

    # Record community activity
    DebateTransitionService.record_voting_opened(debate, debate.created_by)

    # Create pending vote notifications for all participants
    debate.debate_participants.each do |participant|
      next if participant.user == debate.created_by

      Notification.create!(
        user: participant.user,
        category: "pending_vote",
        notifiable: debate,
        triggered_by: debate.created_by,
        message: "You haven't voted in \"#{debate.title}\" yet",
        metadata: { debate_title: debate.title, phase: "voting" }
      )
    end

    # Mark all pending reply notifications as read
    Notification.where(
      user: debate.debate_participants.pluck(:user_id),
      category: "pending_reply",
      notifiable: debate,
      read_at: nil
    ).update_all(read_at: Time.current)
  end

  def transition_to_verdict(debate)
    return unless debate.voting? && debate.voting_ended?

    # Calculate winner
    winning_claim = debate.claims
      .joins(:final_votes)
      .group("claims.id")
      .select("claims.*, AVG(final_votes.score) as avg_score")
      .order("avg_score DESC")
      .first

    debate.update!(
      phase: "verdict",
      verdict: "Winner: #{winning_claim&.title || 'No winner determined'}"
    )

    GenerateVerdictJob.perform_async(debate.id)

    # Record community activity
    DebateTransitionService.record_verdict_published(debate, debate.created_by, winning_claim)

    # Record user activity for winner
    if winning_claim
      UserActivityService.record_debate_won(winning_claim.user, debate, winning_claim)
      UserActivityService.record_claim_won(winning_claim.user, debate, winning_claim)
    end

    # Mark all pending vote notifications as read
    Notification.where(
      user: debate.debate_participants.pluck(:user_id),
      category: "pending_vote",
      notifiable: debate,
      read_at: nil
    ).update_all(read_at: Time.current)
  end
end
