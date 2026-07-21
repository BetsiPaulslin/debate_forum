# app/controllers/admin/dashboard_controller.rb
class Admin::DashboardController < ApplicationController
  before_action :authenticate_user!
  before_action :require_admin
  def index
    @active_tab = params[:tab] || "overview"
  end

  # Turbo endpoint for lazy loading tab content
  def tab
    @tab = params[:tab] || "overview"
    load_tab_data(@tab)
  end

  private

  def load_tab_data(tab)
    case tab
    when "overview"
      @attention_items = fetch_attention_items
      @upcoming_transitions = fetch_upcoming_transitions
      @recent_activities = fetch_recent_activities
    when "debates"
      @debate = Debate.new
      @debates = Debate.all
      @categories = Category.all
      # @debate_stats = fetch_debate_stats
      # @recent_debates = fetch_recent_debates
    when "moderation"
      @reports = moderation_reports
    when "users"
      @users = fetch_recent_users
    end
  end

  def fetch_attention_items
    [
      { icon: "⚠️", title: "Pending Reviews", description: "3 debates awaiting review", action: "Review now" },
      { icon: "🔔", title: "Expiring Soon", description: "2 debates ending in 24 hours", action: "Take action" }
    ]
  end

  def fetch_upcoming_transitions
    [
      { debate_title: "Climate Change Debate", next_phase: "voting", time: 2.hours.from_now },
      { debate_title: "Economic Policy", next_phase: "closing", time: 5.hours.from_now }
    ]
  end

  def fetch_recent_activities
    [
      { icon: "📝", message: "New debate created: <strong>Tech Ethics</strong>", time: 30.minutes.ago },
      { icon: "👤", message: "User <strong>@john_doe</strong> joined", time: 1.hour.ago }
    ]
  end

  def fetch_debate_stats
    { total: 25, active: 12, completed: 8, pending: 5 }
  end

  def fetch_recent_debates
    # Debate.recent.limit(5)
    # Debate.all
    false
  end

  def fetch_pending_reports
    [
      { id: 1, type: "Spam", content: "Inappropriate comment", reported_by: "user@example.com", time: 10.minutes.ago },
      { id: 2, type: "Harassment", content: "Offensive post", reported_by: "user2@example.com", time: 30.minutes.ago }
    ]
  end

  def fetch_flagged_content
    [
      { id: 1, type: "Comment", content: "Suspicious link", flag_count: 3, status: "pending" },
      { id: 2, type: "Debate", content: "Misleading title", flag_count: 5, status: "reviewing" }
    ]
  end

  def fetch_moderation_queue
    [
      { id: 1, item: "Comment #123", action: "Review", priority: "high", time: 5.minutes.ago },
      { id: 2, item: "Debate #456", action: "Approve", priority: "medium", time: 15.minutes.ago }
    ]
  end

  def fetch_user_metrics
    { total: 150, active: 45, new_today: 3, blocked: 2 }
  end

  def fetch_recent_users
    User.all.limit(5)
  end

  def fetch_user_activity
    {
      sign_ups: 12,
      comments: 89,
      debates_created: 15,
      votes_cast: 234
    }
  end

  require "ostruct"


  def moderation_reports
    [
  OpenStruct.new(
    id: 1,
    debate_title: "AI in Software Engineering",
    claim_content: "AI will eventually replace all software engineers within the next decade.",
    reply_content: "This is completely false and shows you have no understanding of AI limitations.",
    reason: "Personal Attack",
    reporter_name: "Sarah J.",
    created_at: 2.hours.ago
  ),
  OpenStruct.new(
    id: 2,
    debate_title: "Should Go Replace Python?",
    claim_content: "Go's simplicity makes it superior for teaching beginners compared to Python.",
    reply_content: "You're clearly biased and have never taught a class in your life.",
    reason: "Harassment",
    reporter_name: "Mike R.",
    created_at: 4.hours.ago
  ),
  OpenStruct.new(
    id: 3,
    debate_title: "Remote Work Productivity",
    claim_content: "Remote employees are always less productive than office workers.",
    reply_content: "Only lazy people believe that nonsense.",
    reason: "Insult",
    reporter_name: "Emily T.",
    created_at: 6.hours.ago
  ),
  OpenStruct.new(
    id: 4,
    debate_title: "Java vs Kotlin",
    claim_content: "Kotlin should completely replace Java in enterprise development.",
    reply_content: "Your opinion is worthless if you have never worked on enterprise systems.",
    reason: "Harassment",
    reporter_name: "David K.",
    created_at: 8.hours.ago
  ),
  OpenStruct.new(
    id: 5,
    debate_title: "AI Generated Art",
    claim_content: "AI-generated art should be considered real art.",
    reply_content: "People like you are ruining creativity.",
    reason: "Toxic Language",
    reporter_name: "Lisa M.",
    created_at: 1.day.ago
  )
]
  end
end
