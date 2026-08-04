class HomeController < ApplicationController
  def index
    if current_user
      authenticated_user
    else
      guest_user
    end
  end

  def authenticated_user
    @pending_notifications = Notification
      .where(user: current_user)
      .unread
      .pending_actions
      .recent
      .includes(:notifiable)  # Eager load debate

    @recent_activities = UserActivity
      .for_user(current_user)
      .recent
      .limit(20)
      .includes(:source)

    @grouped_activities = @recent_activities.group_by(&:group_date)

    @community_activities = DebateTransition
      .recent
      .limit(20)
      .includes(:debate, :actor)

    @grouped_community_activities = @community_activities.group_by(&:group_date)

    # @user_stats = UserStatsService.new(current_user).stats
    @user_stats = current_user&.user_stat || {}

    @upcoming_debates = Debate
      .where(phase: "upcoming")
      .where("starts_at > ?", Time.current)
      .order(starts_at: :asc)
      .limit(5)
    @trending_tags = TrendingTagsService.fetch
  end

  def guest_user
    @categories = Category.all
    @featured_debates = Debate.limit(6)
  end
end
