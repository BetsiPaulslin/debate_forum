class UsersController < ApplicationController
  def edit
    @user = current_user
  end

  def update
    @user = User.find(params[:id])
    if @user.update(user_params)
      flash.now[:notice] = "Profile updated successfully."

      respond_to do |format|
        format.turbo_stream
        format.html { redirect_to edit_user_path(@user), notice: "Profile updated." }
      end
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def check_username
    username = params[:username].to_s.strip

    @available =
      username.present? &&
      !User.exists?(username: username)

    @username = username

    render :username_status
  end

  def remove_avatar
    @user = User.find(params[:id])
    @user.avatar.purge

    render :update
  end

  def contributor
    @user = User.find_by!(username: params[:username])

    # Use stored stats instead of calculating on the fly
    if @user.user_stat.nil? || @user.user_stat.last_calculated_at < 1.hour.ago
      UserStatsService.new(@user).calculate_and_save!
    end

    @stats = @user.stats
    @achievements = @user.user_achievements
    @awards = @stats.awards
    @featured_contributions = @user.claims.includes(:debate, :discussion_votes).limit(5)
    @debate_history = @user.debates.order(created_at: :desc).limit(10)
    @is_own_profile = user_signed_in? && current_user == @user

    render :contributor
  end

  private

  def user_params
    params.require(:user).permit(
      :first_name,
      :last_name,
      :username,
      :biography,
      :contribution_philosophy,
      :avatar,
      (:active if current_user.admin?),
      (:admin if current_user.admin?),
      # :theme,
      interests: [],
      notification_preferences: {}
    )
  end

  def set_user
    @user = User.find(params[:id])
  end

  def calculate_awards(user)
    {
      winning_arguments: user.claims.joins(:debate).where(debates: { phase: "verdict" }).count,
      community_favorites: user.claims.where("discussion_votes_count >= ?", 10).count,
      accepted_rebuttals: user.claims.where(stance: "con").count,
      moderator_highlights: user.claims.where("discussion_votes_count >= ?", 20).count
    }
  end

  def frequently_debated_topics(user)
    user.claims
        .joins(debate: :category)
        .group("categories.name")
        .count
        .sort_by { |_, count| -count }
        .first(6)
        .to_h
  end
end
