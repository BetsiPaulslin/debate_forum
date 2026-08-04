class UsersController < ApplicationController
  before_action :authenticate_user!, only: [ :edit, :update, :remove_avatar ]
  before_action :authorize_current_user!, only: [ :edit, :update, :remove_avatar ]
  before_action :set_user, only: [ :edit, :update, :remove_avatar ]
  def edit
  end

  def update
    if @user.update(user_params)
      flash.now[:notice] = "Profile updated successfully."

      respond_to do |format|
        format.turbo_stream
        format.html { redirect_to edit_user_path(@user), notice: "Profile updated." }
      end
    else
      respond_to do |format|
        format.turbo_stream do
          flash.now[:alert] = @user.errors.full_messages.join(", ")

          render turbo_stream: turbo_stream.replace(
            "toast",
            partial: "shared/toast",
            locals: {
              message: "Unable to update profile. Due to: #{@user.errors.full_messages.join(", ")}",
              type: "error"
            }
          ), status: :unprocessable_entity
        end
        format.html do
          flash.now[:alert] = @user.errors.full_messages.join(", ")
          render :edit, status: :unprocessable_entity
        end
      end
    end
  end

  def check_username
    username = params[:username].to_s.strip

    @available =
      username.present? &&
      username.length >= 3 &&
      !User.find_by(username: username.downcase)

    @username = username

    respond_to do |format|
      format.turbo_stream
      format.html do
        if username.length < 3
          flash.now[:alert] = "Username must be at least 3 characters."
        elsif @available
          flash.now[:notice] = "Username is available"
        else
          flash.now[:alert] = "User name already taken"
        end

        render "devise/registrations/new", status: :unprocessable_entity
      end
    end
  end

  def remove_avatar
    if @user.avatar.purge.nil?
      respond_to do |format|
        format.turbo_stream
        format.html { redirect_to edit_user_path(@user), notice: "Profile Picture removed." }
      end
    else
      respond_to do |format|
        render turbo_stream: turbo_stream.replace(
            "toast",
            partial: "shared/toast",
            locals: {
              message: "Unable to update remove profile picture",
              type: "error"
            }
          ), status: :unprocessable_entity
        format.html { render :edit, alert: "Unable to remove profile picture" }
      end
    end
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
    @frequently_debated_topics = @user.frequently_debated_topics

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

  def authorize_current_user!
    return if current_user.admin? || current_user.id == params[:id]

    redirect_to root_path, alert: "You are not authorized to access this page."
  end
end
