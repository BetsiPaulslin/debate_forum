# app/controllers/chat_controller.rb

class ChatController < ApplicationController
  before_action :verify_authenticity_token, only: [ :create, :quick_action, :generate_debate ]
  before_action :authenticate_user!, only: [ :create, :quick_action, :generate_debate ]

  def create
    message = params[:message]

    if message.blank?
      render json: { error: "Message cannot be empty" }, status: :bad_request
      return
    end

    response = OllamaService.chat(build_prompt(message))

    if response[:error].present?
      render json: { error: response[:error] }, status: :service_unavailable
    else
      render json: { response: response.dig("message", "content") }
    end
  end

  def quick_action
    action_type = params[:action_type]
    message = params[:message]

    responses = {
      "debate" => {
        response: "Great! I'll help you create a debate. Please provide:\n\n📝 **Title**\n📖 **Description**\n📂 **Category**\n\nYou can also click 'Create Debate' to go directly to the form.",
        action: "create_debate"
      },
      "category" => {
        response: "I'll help you request a new category. Please provide:\n\n📂 **Category Name**\n📝 **Description**\n💡 **Reason for adding**\n\nClick 'Send Request' to submit.",
        action: "request_category"
      },
      "help" => {
        response: "I can help you with:\n\n• Creating debates\n• Requesting categories\n• Understanding debate phases\n• Voting and claims\n• Community guidelines\n\nJust ask me anything!",
        action: "help"
      }
    }

    result = responses[action_type] || responses["help"]

    render json: {
      response: result[:response],
      action: result[:action]
    }
  end

  def generate_debate
  category = params[:category]
  topic = params[:topic] || ""
  elaboration = params[:elaboration] || ""
  start_date = params[:start_date] || "now"

  prompt = <<~PROMPT
    Generate a debate title and description for a debate in the category "#{category}".

    Topic/Theme: #{topic}
    Additional details: #{elaboration}

    The debate should be thought-provoking, relevant, and engaging.

    Return the response in this exact JSON format:
    {
      "title": "A concise, engaging debate title (max 60 characters)",
      "description": "A clear, detailed description of the debate topic (2-3 sentences)"
    }

    Only return valid JSON, no other text.
  PROMPT

  response = OllamaService.chat(prompt)

  if response[:error].present?
    render json: { error: response[:error] }, status: :service_unavailable
    return
  end

  content = response.dig("message", "content")

  begin
    json_match = content.match(/\{[\s\S]*\}/)
    if json_match
      data = JSON.parse(json_match[0])

      # Calculate start date based on user preference
      starts_at = case start_date
      when "now"
        Time.current + 5.minutes
      when "today"
        Time.current.beginning_of_day + 12.hours
      when "tomorrow"
        Time.current.beginning_of_day + 1.day + 12.hours
      when "2d"
        Time.current.beginning_of_day + 2.days + 12.hours
      when "1w"
        Time.current.beginning_of_day + 7.days + 12.hours
      else
        Time.current + 1.hour
      end

      render json: {
        title: data["title"],
        description: data["description"],
        starts_at: starts_at.iso8601
      }
    else
      # Fallback parsing
      lines = content.split("\n").reject(&:blank?)
      title = lines.find { |l| l.include?("title") || l.include?("Title") } || lines.first
      description = lines.find { |l| l.include?("description") || l.include?("Description") } || lines.last

      render json: {
        title: title.gsub(/["']/, "").strip,
        description: description.gsub(/["']/, "").strip,
        starts_at: Time.current + 1.hour
      }
    end
  rescue => e
    render json: {
      error: "Failed to parse AI response",
      fallback_title: "Debate about #{category}",
      fallback_description: "A thought-provoking debate about #{category}. #{topic.present? ? "Related to: #{topic}" : ""}",
      starts_at: Time.current + 1.hour
    }, status: :unprocessable_entity
  end
end

  private

  def build_prompt(message)
    context = [
      "You are a helpful AI assistant for a debate forum.",
      "You help users create debates, request categories, and understand the platform.",
      "Keep responses concise and friendly.",
      "Provide clear next steps."
    ].join(" ")

    <<~PROMPT
      #{context}

      User: #{message}

      Provide a helpful, concise response.
    PROMPT
  end
end
