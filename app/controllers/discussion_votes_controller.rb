class DiscussionVotesController < ApplicationController
  before_action :authenticate_user!
  before_action :set_claim
  before_action :set_debate
  before_action :set_vote, only: [ :update, :destroy ]

  def create
    @vote = @claim.discussion_votes.new(vote_params)
    @vote.user = current_user

    if @vote.save
      respond_to do |format|
        format.html { redirect_to debate_path(@claim.debate), notice: "Vote recorded!" }
        format.turbo_stream { render "discussion_votes/update_vote_turbo_stream" }
        format.json { render json: { success: true, vote_value: @vote.up? ? 1 : -1, total_votes: @claim.total_discussion_votes } }
      end
    else
      respond_to do |format|
        format.html { redirect_to debate_path(@claim.debate), alert: @vote.errors.full_messages.join(", ") }
        format.json { render json: { success: false, errors: @vote.errors.full_messages }, status: :unprocessable_entity }
      end
    end
  end

  def update
    if @vote.update!(vote_params)
      respond_to do |format|
        format.html { redirect_to debate_path(@claim.debate), notice: "Vote updated!" }
        format.turbo_stream { render "discussion_votes/update_vote_turbo_stream" }
        format.json { render json: { success: true, vote_value: @vote.up? ? 1 : -1, total_votes: @claim.total_discussion_votes } }
      end
    else
      respond_to do |format|
        format.html { redirect_to debate_path(@claim.debate), alert: @vote.errors.full_messages.join(", ") }
        format.json { render json: { success: false, errors: @vote.errors.full_messages }, status: :unprocessable_entity }
      end
    end
  end

  def destroy
    if @vote.destroy!
      respond_to do |format|
        format.html { redirect_to debate_path(@claim.debate), notice: "Vote removed!" }
        format.turbo_stream
        format.json { render json: { success: true, total_votes: @claim.total_discussion_votes } }
      end
    else
      respond_to do |format|
        format.html { redirect_to debate_path(@claim.debate), alert: "Unable to remove vote." }
        format.json { render json: { success: false }, status: :unprocessable_entity }
      end
    end
  end

  private

  def set_claim
    @claim = Claim.find(params[:claim_id])
  end

  def set_debate
    @debate = @claim.debate
  end

  def set_vote
    @vote = @claim.discussion_votes.find_by(user: current_user)
    unless @vote
      redirect_to debate_path(@claim.debate), alert: "You haven't voted on this claim."
    end
  end

  def vote_params
    params.require(:discussion_vote).permit(:vote_value)
  end
end
