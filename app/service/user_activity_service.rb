# app/services/user_activity_service.rb

class UserActivityService
  def self.record_claim_submitted(user, claim)
    create_activity(
      user: user,
      activity_type: "claim_submitted",
      source: claim,
      title: claim.title,
      subtitle: "Submitted a claim in \"#{claim.debate.title}\"",
      preview: claim.body.truncate(150),
      metadata: {
        debate_id: claim.debate.id,
        debate_title: claim.debate.title,
        stance: claim.stance
      }
    )
  end

  def self.record_reply(user, claim)
    create_activity(
      user: user,
      activity_type: "reply",
      source: claim,
      title: claim.title,
      subtitle: "Replied to \"#{claim.debate.title}\"",
      preview: claim.body.truncate(150),
      metadata: {
        debate_id: claim.debate.id,
        debate_title: claim.debate.title,
        stance: claim.stance
      }
    )
  end

  def self.record_vote_cast(user, vote)
    create_activity(
      user: user,
      activity_type: "vote_cast",
      source: vote,
      title: "Voted in \"#{vote.claim.debate.title}\"",
      subtitle: "Cast a vote in debate",
      preview: "Voted on claim: #{vote.claim.title.truncate(80)}",
      metadata: {
        debate_id: vote.claim.debate.id,
        debate_title: vote.claim.debate.title,
        claim_id: vote.claim.id,
        claim_title: vote.claim.title,
        score: vote.score
      }
    )
  end

  def self.record_debate_joined(user, debate)
    create_activity(
      user: user,
      activity_type: "debate_joined",
      source: debate,
      title: "Joined \"#{debate.title}\"",
      subtitle: "Became a participant",
      metadata: {
        debate_id: debate.id,
        debate_title: debate.title
      }
    )
  end

  def self.record_debate_created(user, debate)
    create_activity(
      user: user,
      activity_type: "debate_created",
      source: debate,
      title: debate.title,
      subtitle: "Created a new debate",
      metadata: {
        debate_id: debate.id,
        debate_title: debate.title,
        category: debate.category.name
      }
    )
  end

  def self.record_debate_destroyed(user, debate)
    create_activity(
      user: user,
      activity_type: "debate_destroyed",
      source: nil,  # Source is destroyed, can't reference
      source_type: "Debate",
      title: debate.title,
      subtitle: "Deleted a debate",
      preview: "Debate \"#{debate.title}\" was deleted",
      metadata: {
        debate_id: debate.id,
        debate_title: debate.title,
        category: debate.category&.name,
        deleted_at: Time.current
      }
    )
  end

  def self.record_debate_won(user, debate, winning_claim)
    create_activity(
      user: user,
      activity_type: "debate_won",
      source: debate,
      title: debate.title,
      subtitle: "Won the debate!",
      preview: "Winning claim: #{winning_claim.title}",
      metadata: {
        debate_id: debate.id,
        debate_title: debate.title,
        winning_claim_id: winning_claim.id,
        winning_claim_title: winning_claim.title
      }
    )
  end

  def self.record_claim_won(user, debate, winning_claim)
    create_activity(
      user: user,
      activity_type: "claim_won",
      source: winning_claim,
      title: "Your claim won in \"#{debate.title}\"",
      subtitle: "Your claim was selected as the winner",
      preview: winning_claim.title,
      metadata: {
        debate_id: debate.id,
        debate_title: debate.title,
        claim_id: winning_claim.id,
        claim_title: winning_claim.title
      }
    )
  end

  def self.record_achievement(user, achievement_name)
    create_activity(
      user: user,
      activity_type: "achievement",
      source: user,
      title: achievement_name,
      subtitle: "Unlocked achievement",
      preview: "🏆 Milestone reached",
      metadata: {
        achievement: achievement_name
      }
    )
  end

  def self.record_reply(user, reply)
    create_activity(
      user: user,
      activity_type: "reply",
      source: reply,
      title: reply.claim.title,
      subtitle: "Replied to \"#{reply.claim.title}\"",
      preview: reply.body.truncate(100),
      metadata: {
        claim_id: reply.claim.id,
        claim_title: reply.claim.title,
        debate_id: reply.claim.debate.id,
        debate_title: reply.claim.debate.title
      }
    )
  end

  def self.record_nested_reply(user, reply)
    create_activity(
      user: user,
      activity_type: "reply",
      source: reply,
      title: reply.claim.title,
      subtitle: "Replied to a reply in \"#{reply.claim.title}\"",
      preview: reply.body.truncate(100),
      metadata: {
        claim_id: reply.claim.id,
        claim_title: reply.claim.title,
        debate_id: reply.claim.debate.id,
        debate_title: reply.claim.debate.title,
        parent_reply_id: reply.parent_id
      }
    )
  end

  private

  def self.create_activity(params)
    UserActivity.create!(params)
  end
end
