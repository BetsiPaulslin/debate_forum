class FinalVotesController < ApplicationController
  before_action :authenticate_user!
  def create
    @debate = Debate.find(params[:debate_id])

    FinalVote.transaction do
      params[:votes].present? && params[:votes].each do |claim_id, vote|
        FinalVote.find_or_initialize_by(
          user: current_user,
          claim_id: claim_id,
        ).update!(score: vote[:score])
      end
    end

    respond_to do |format|
      format.html { redirect_to @debate, notice: "Votes submitted." }
    end

  rescue ActiveRecord::RecordInvalid => e
    pp e
    respond_to do |format|
      format.turbo_stream do
        render turbo_stream: turbo_stream.replace(
          "toast",
          partial: "shared/toast",
          locals: { message: e.record.errors.full_messages.to_sentence, type: "error" }
        ), status: :unprocessable_entity
      end

      format.html do
        redirect_to @debate, alert: e.record.errors.full_messages.to_sentence
      end
    end
  end
end
