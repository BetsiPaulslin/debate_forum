class DebatesController < ApplicationController
  PER_PAGE = 10
  before_action :set_debate, only: [ :show ]
  before_action :authenticate_user!, only: [ :create_from_chat ]

  def index
    page = params[:page].to_i
    page = 1 if page < 1

    @filtered_debates = filter_debates
    @debates = @filtered_debates
                .offset((page - 1) * PER_PAGE)
                .limit(PER_PAGE)

    @total_count = @filtered_debates.length
    @next_page = page + 1 if @total_count > page * PER_PAGE

    set_view_variables

    respond_to do |format|
      format.html
      format.turbo_stream
    end
  end

  def search
    @debates = Debate.where("title ILIKE ? OR description ILIKE ?", "%#{params[:q]}%", "%#{params[:q]}%")
    @debates = filter_debates(@debates)
    set_view_variables

    render :index
  end

  def filter
    @debates = filter_debates(Debate.all)
    set_view_variables

    render :index
  end

  def show
    @participants_count = @debate.participants.count
    @claims = @debate.claims
        .includes(:user, :replies)
        .ordered_by_votes
    @participants_count = @debate.participants.count
    @claims_count = @debate.claims.count
    case @debate.phase
    when "voting"
      @user_votes = current_user.final_votes
                            .where(claim_id: @claims.pluck(:id))
                            .pluck([ :claim_id, :score ]).to_h if current_user
    when "verdict"
      @verdict = @debate.verdict_summary
      @top_contributors = @debate.top_contributors(3)
      @rating_breakdown = @debate.rating_breakdown
      @current_user_stats = current_user.contribution_for(@debate) if current_user
    when "archived"
      @verdict = @debate.verdict_summary
    end
  end

  def create_from_chat
    @debate = Debate.new(debate_params)
    @debate.created_by = current_user || User.first
    @debate.phase = "upcoming"
    @debate.starts_at ||= Time.current + 1.hour
    @debate.discussion_duration ||= 48
    @debate.voting_duration ||= 72

    if @debate.save
      # Create debate participant for creator
      DebateParticipant.find_or_create_by!(
        user: @debate.created_by,
        debate: @debate
      )

      # Create user activity
      UserActivityService.record_debate_created(@debate.created_by, @debate)

      # Create debate transition
      DebateTransitionService.record_new_debate(@debate, @debate.created_by)

      # Send notification (optional)
      # NotificationService.notify_debate_created(@debate)

      render json: {
        success: true,
        id: @debate.id,
        title: @debate.title,
        slug: @debate.slug,
        url: debate_url(@debate),
        message: "Debate created successfully!"
      }, status: :created
    else
      render json: {
        success: false,
        errors: @debate.errors.full_messages
      }, status: :unprocessable_entity
    end
  end

   private

  def set_debate
    @debate = Debate.friendly.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    redirect_to debates_path, alert: "Debate not found"
  end

  def set_view_variables
    @categories = Category.all
    @selected_category = params[:category]
    @selected_phase = params[:phase]
    @sort_by = params[:sort_by] || "newest"
    @search_query = params[:search] || params[:q]
  end

  def filter_debates(debates = Debate)
    # Category filter
    if params[:category].present?
      debates = debates.where(category_id: params[:category]) rescue []
    end

    # Phase filter
    if params[:phase].present?
      debates = debates.where(phase: params[:phase])
    end

    # Search filter
    if params[:search].present?
      debates = debates.where("title ILIKE ? OR description ILIKE ?", "%#{params[:search]}%", "%#{params[:search]}%")
    end

    # Tag filter
    if params[:tag].present?
      debates = debates.with_tag(params[:tag])
    end

    # Sorting
    case params[:sort_by]
    when "most_active"
      debates = debates.left_joins(:claims).group(:id).order("COUNT(claims.id) DESC")
    when "most_participants"
      debates = debates.left_joins(:debate_participants).group(:id).order("COUNT(debate_participants.id) DESC")
    when "highest_rated"
      debates = debates.left_joins(claims: :final_votes).group(:id).order("AVG(final_votes.score) DESC")
    when "ending_soon"
      debates = debates.where(phase: [ "discussion", "voting" ]).order(:starts_at)
    else
      debates = debates.order(created_at: :desc)
    end

    debates
  end

  def debate_params
    params.require(:debate).permit(:title, :description, :category_id, :starts_at, :discussion_duration, :voting_duration, tags: [])
  end
end
