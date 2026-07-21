class DebateTransitionService
  def self.record_new_debate(debate, actor)
    create_transition(
      debate: debate,
      actor: actor,
      event_type: "new_debate",
      title: "New debate published",
      subtitle: debate.title,
      badge_label: "New",
      metadata: {
        phase: "upcoming",
        starts_at: debate.starts_at,
        category: debate.category.name
      }
    )
  end

  def self.record_discussion_started(debate, actor)
    create_transition(
      debate: debate,
      actor: actor,
      event_type: "discussion_started",
      title: "Discussion started",
      subtitle: debate.title,
      badge_label: "New",
      metadata: {
        phase: "discussion",
        started_at: Time.current
      }
    )
  end

  def self.record_voting_opened(debate, actor)
    create_transition(
      debate: debate,
      actor: actor,
      event_type: "voting_opened",
      title: "Voting opened",
      subtitle: "Voting now open for \"#{debate.title}\"",
      badge_label: "Voting",
      metadata: {
        phase: "voting",
        started_at: Time.current
      }
    )
  end

  def self.record_verdict_published(debate, actor, winning_claim)
    create_transition(
      debate: debate,
      actor: actor,
      event_type: "verdict_published",
      title: "Verdict published",
      subtitle: "Winner announced for \"#{debate.title}\"",
      preview: "Winner: #{winning_claim&.title || 'No winner'}",
      badge_label: "Verdict",
      metadata: {
        phase: "verdict",
        winning_claim_id: winning_claim&.id,
        winning_claim_title: winning_claim&.title,
        verdict: debate.verdict
      }
    )
  end

  def self.record_new_claim(debate, actor, claim)
    create_transition(
      debate: debate,
      actor: actor,
      event_type: "new_claim",
      title: "New claim added",
      subtitle: debate.title,
      preview: "By #{actor.username}",
      badge_label: "Claim",
      metadata: {
        claim_id: claim.id,
        claim_title: claim.title,
        stance: claim.stance
      }
    )
  end

  def self.record_debate_updated(debate, actor, changes)
    create_transition(
      debate: debate,
      actor: actor,
      event_type: "debate_updated",
      title: "Debate updated",
      subtitle: debate.title,
      preview: changes,
      badge_label: "Updated",
      metadata: {
        changes: changes,
        updated_at: Time.current
      }
    )
  end

  def self.record_achievement_unlocked(debate, actor, achievement_name)
    create_transition(
      debate: debate,
      actor: actor,
      event_type: "achievement_unlocked",
      title: achievement_name,
      subtitle: "Achievement unlocked",
      preview: "🏆 Milestone reached by #{actor.username}",
      badge_label: "Achievement",
      metadata: {
        user_id: actor.id,
        username: actor.username,
        achievement: achievement_name
      }
    )
  end

  private

  def self.create_transition(params)
    DebateTransition.create!(params)
  end
end
