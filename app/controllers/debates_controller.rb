class DebatesController < ApplicationController
  PER_PAGE = 4
  before_action :set_debate, only: [ :show ]
  # before_action :authenticate_user!, only: [ :new, :create ]

  def index
    page = params[:page].to_i
    page = 1 if page < 1

    @filtered_debates = filter_debates
    @debates = @filtered_debates
                .offset((page - 1) * PER_PAGE)
                .limit(PER_PAGE)

    @total_count = @filtered_debates.length
    @next_page = page + 1 if @total_count > page * PER_PAGE

    @categories = Category.all
    @selected_category = params[:category]
    @selected_phase = params[:phase]
    @sort_by = params[:sort_by] || "newest"
    @search_query = params[:search]

    respond_to do |format|
      format.html
      format.turbo_stream
    end
  end

  def search
    @debates = Debate.where("title ILIKE ? OR description ILIKE ?", "%#{params[:q]}%", "%#{params[:q]}%")
    @debates = filter_debates(@debates)
    @debates = @debates.page(params[:page]).per(8)

    render :index
  end

  def filter
    @debates = filter_debates(Debate.all)
    @debates = @debates.page(params[:page]).per(8)

    render :index
  end

  def show
    @claims = @debate.claims
      .includes(:user, :replies)
      .ordered_by_votes
    @claims_count = @debate.claims.count

    @user_votes = current_user.final_votes
                          .where(claim_id: @claims.pluck(:id))
                          .pluck([ :claim_id, :score ]).to_h


    # upcoming
    @participants_count = @debate.participants.count
    # verdict
    @verdict = @debate.verdict_summary
    @top_contributors = @debate.top_contributors(3)
    @rating_breakdown = @debate.rating_breakdown
    @current_user_stats = current_user.contribution_for(@debate)
    # archive
    @verdict = @debate.verdict_summary
  end

   private

  def set_debate
    @debate = Debate.find(params[:id])
  end

  def filter_debates(debates = Debate)
    # Category filter
    if params[:category].present?
      debates = debates.where(category_id: params[:category])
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
end
