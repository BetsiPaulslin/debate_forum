# app/services/debate_verdict_service.rb

class DebateVerdictService
  def initialize(debate)
    @debate = debate
  end

  def generate_verdict
    prompt = build_prompt
    response = OllamaService.chat(prompt)
    response.dig("message", "content")
  end

  private

  def build_prompt
    <<~PROMPT
      You are an impartial debate moderator.

      You will be given:
      - The debate topic.
      - The debate description (optional).
      - All claims and replies.
      - The community rating for each claim (Excellent, Good, Weak, Poor, Total Score).

      Your task is to generate a concise **Verdict Summary**.

      Instructions:
      - Read all claims and replies before making a conclusion.
      - Treat community ratings as a measure of how persuasive each argument was, not as absolute truth.
      - Give greater weight to highly-rated claims while still considering significant opposing arguments.
      - Merge duplicate or similar points into a single idea.
      - Ignore off-topic or very poorly-rated claims unless they introduce an important perspective.
      - Remain completely neutral and objective.
      - Do not mention usernames or quote claims verbatim.
      - Do not declare a factual winner unless the discussion clearly demonstrates one through the quality and support of arguments.
      - Keep the summary between 10-20 words.

      The verdict should explain:
      1. The central points made by each side.
      2. Which arguments were most persuasive based on the discussion and community ratings.
      3. The major counterarguments raised.
      4. The overall outcome of the debate.
      5. Any unresolved questions or limitations.

      Write the output as a single section titled:

      ## Verdict Summary

      ---

      ## Debate Topic
      #{@debate.title}

      ## Debate Description
      #{@debate.description || "No description provided."}

      ## Claims and Replies

      #{formatted_claims_and_replies}

      ## Community Ratings
      #{formatted_ratings}
    PROMPT
  end

  def formatted_claims_and_replies
    output = ""
    print(@debate.claims.size)

    @debate.claims.each_with_index do |claim, index|
      output += "\n### Claim #{index + 1}: #{claim.title}\n"
      output += "Stance: #{claim.stance.capitalize}\n"
      output += "Argument: #{claim.body}\n"

      if claim.replies.any?
        output += "\nReplies to this claim:\n"
        claim.replies.ordered_by_votes.each_with_index do |reply, reply_index|
          output += "  - Reply #{reply_index + 1}: #{reply.body}\n"
          output += "    Stance: #{reply.stance.capitalize}\n" if reply.stance.present?
        end
      end

      output += "\n---\n"
    end

    output
  end

  def formatted_ratings
    output = ""

    @debate.claims.ordered_by_votes.each do |claim|
      total_votes = claim.final_votes.count

      if total_votes == 0
        output += "- #{claim.title}: No votes\n"
        next
      end

      # Use enum values directly from the model
      avg_score = claim.final_votes.average(:score).to_f.round(1)

      rating = if avg_score >= 3.5
        "Excellent"
      elsif avg_score >= 2.5
        "Good"
      elsif avg_score >= 1.5
        "Moderate"
      elsif avg_score >= 0.5
        "Weak"
      else
        "Neutral"
      end

      output += "- #{claim.title}: #{rating} (Avg: #{avg_score}/4, #{total_votes} votes)\n"
    end

    output
  end
end
