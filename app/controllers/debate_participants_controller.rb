class DebateParticipantsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_debate

  def create
    @participation = DebateParticipant.new(
      user: current_user,
      debate: @debate
    )

    if @participation.save
      # Record user activity
      UserActivityService.record_debate_joined(current_user, @debate)

      respond_to do |format|
        format.html { redirect_to @debate, notice: "You've joined the debate!" }
        format.turbo_stream
      end
    else
      respond_to do |format|
        format.html { redirect_to @debate, alert: "Unable to join debate." }
        format.turbo_stream { render :error, status: :unprocessable_entity }
      end
    end
  end

  def destroy
    @participation = DebateParticipant.find_by(
      user: current_user,
      debate: @debate
    )

    if @participation&.destroy
      respond_to do |format|
        format.html { redirect_to @debate, notice: "You've left the debate." }
        format.turbo_stream
      end
    else
      respond_to do |format|
        format.html { redirect_to @debate, alert: "Unable to leave debate." }
        format.turbo_stream { render :error, status: :unprocessable_entity }
      end
    end
  end

  private

  def set_debate
    @debate = Debate.find(params[:id])
  end
end
