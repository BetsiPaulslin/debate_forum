class GenerateVerdictJob
  include Sidekiq::Job
  sidekiq_options queue: :default, retry: 3

  def perform(debate_id, user_id = nil)
    @debate = Debate.find(debate_id)

    # Check if Ollama is running
    unless OllamaService.running?
      log_error("Ollama is not running")
      notify_user("AI service is not available. Please try again later.", "error")
      return
    end

    # Check if verdict already exists
    if @debate.verdict.present?
      log_info("Verdict already exists for debate #{debate_id}")
      notify_user("Verdict already exists for this debate.", "notice")
      return
    end

    start_time = Time.current
    log_info("Starting verdict generation for debate: #{@debate.id}")

    begin
      # Generate the verdict
      service = DebateVerdictService.new(@debate)
      response = service.generate_verdict

      elapsed = Time.current - start_time

      if response.is_a?(Hash) && response[:error].present?
        log_error("Failed to generate verdict: #{response[:error]}")
        notify_user("Failed to generate verdict: #{response[:error]}", "error")
        return
      end

      if response.present?
        # Save verdict
        @debate.update!(
          verdict: response
        )

        log_info("Verdict generated in #{elapsed.round(2)}s")
        notify_user("Verdict generated successfully in #{elapsed.round(1)}s!", "success")
      else
        log_error("Failed to generate verdict - empty response")
        notify_user("Failed to generate verdict. Please try again.", "error")
      end

    rescue => e
      log_error("Job error: #{e.message}")
      log_error(e.backtrace.join("\n"))
      notify_user("An error occurred: #{e.message}", "error")
      raise e
    end
  end

  private

  def log_info(message)
    Rails.logger.info("[GenerateVerdictJob] #{message}")
  end

  def log_error(message)
    Rails.logger.error("[GenerateVerdictJob] ❌ #{message}")
  end

  def notify_user(message, type = "notice")
    debate_participants = @debate.participants
    return if debate_participants.blank?

    debate_participants.each do |participant|
      Notification.create!(
        user: participant,
        category: "verdict_announcement",
        notifiable: debate,
        triggered_by: debate.created_by,
        message: "Verdict published for \"#{debate.title}\"",
        metadata: {
          debate_title: debate.title,
          verdict: debate.verdict,
          winner: winning_claim&.title
        }
      )
    end
  rescue => e
    Rails.logger.error("Failed to notify user: #{e.message}")
  end
end
