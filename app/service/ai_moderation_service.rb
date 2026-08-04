# app/services/ai_moderation_service.rb

class AiModerationService
  def initialize(report)
    @report = report
    @content = report.reportable
    @reporter = report.reporter
    @reported_user = report.reported_user
  end

  def analyze
    # Build prompt for AI
    prompt = build_prompt

    # Send to Ollama
    response = OllamaService.chat(prompt)

    if response[:error].present?
      return { error: response[:error] }
    end

    content = response.dig("message", "content")
    parse_response(content)
  end

  private

  def build_prompt
    <<~PROMPT
      You are an AI moderation assistant for a debate forum.

      A user has reported content for moderation.

      Report Details:
      - Reported by: #{@reporter.username}
      - Reported User: #{@reported_user.username}
      - Reason: #{@report.reason}
      - Additional Details: #{@report.details || "None"}

      Content being reported:
      #{@content.body}

      Content Type: #{@content.class.name}
      Context: #{@content.respond_to?(:debate) ? "Debate: #{@content.debate.title}" : "N/A"}

      Analyze this report and provide:
      1. Whether this is a valid report (true/false)
      2. Confidence score (0-1)
      3. Recommended action: one of [resolve, warn, suspend, ban]
      4. Brief explanation of your decision

      Return the response in this JSON format:
      {
        "valid": true/false,
        "confidence": 0.95,
        "recommended_action": "warn",
        "explanation": "Brief explanation of the decision"
      }

      Only return valid JSON, no other text.
    PROMPT
  end

  def parse_response(content)
    begin
      json_match = content.match(/\{[\s\S]*\}/)
      if json_match
        data = JSON.parse(json_match[0])

        {
          valid: data["valid"],
          confidence: data["confidence"],
          recommended_action: data["recommended_action"],
          explanation: data["explanation"]
        }
      else
        {
          valid: false,
          confidence: 0.5,
          recommended_action: "dismiss",
          explanation: "Unable to parse AI response"
        }
      end
    rescue => e
      {
        valid: false,
        confidence: 0.5,
        recommended_action: "dismiss",
        explanation: "Error analyzing report: #{e.message}"
      }
    end
  end
end
