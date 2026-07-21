class RepliesController < ApplicationController
  before_action :authenticate_user!
  before_action :set_debate
  before_action :set_claim
  before_action :set_reply, only: [ :update, :destroy, :vote ]

  def create
    @reply = @claim.replies.new(reply_params)
    @reply.user = current_user

    if @reply.save
      # Record user activity
      if @reply.parent_id.present?
        UserActivityService.record_nested_reply(current_user, @reply)
      else
        UserActivityService.record_reply(current_user, @reply)
      end

      respond_to do |format|
        format.html { redirect_to debate_path(@debate), notice: "Reply posted successfully!" }
        format.turbo_stream
      end
    else
      respond_to do |format|
        format.html { redirect_to debate_path(@debate), alert: "Unable to post reply." }
        format.turbo_stream { render turbo_stream: turbo_stream.replace("reply_form", partial: "replies/form", locals: { claim: @claim, reply: @reply }) }
      end
    end
  end

  def update
    if @reply.update(reply_params)
      respond_to do |format|
        format.html { redirect_to debate_path(@debate), notice: "Reply updated!" }
        format.turbo_stream
      end
    else
      respond_to do |format|
        format.html { redirect_to debate_path(@debate), alert: "Unable to update reply." }
        format.turbo_stream { render turbo_stream: turbo_stream.replace("reply_#{@reply.id}", partial: "replies/form", locals: { claim: @claim, reply: @reply }) }
      end
    end
  end

  def destroy
    @reply.destroy!

    respond_to do |format|
      format.html { redirect_to debate_path(@debate), notice: "Reply deleted!" }
      format.turbo_stream
    end
  end

  def vote
    value = params[:value].to_i
    @reply.update(vote_value: @reply.vote_value + value)

    respond_to do |format|
      format.html { redirect_to debate_path(@debate), notice: "Vote recorded!" }
      format.json { render json: { votes: @reply.vote_value } }
    end
  end

  private

  def set_debate
    @debate = Debate.find(params[:debate_id])
  end

  def set_claim
    @claim = @debate.claims.find(params[:claim_id])
  end

  def set_reply
    @reply = @claim.replies.find(params[:id])
  end

  def reply_params
    params.require(:reply).permit(:body, :stance, :parent_id)
  end
end
