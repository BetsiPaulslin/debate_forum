class ClaimsController < ApplicationController
  before_action :authenticate_user!
  def create
    @debate = Debate.find(params[:debate_id])
    @claim = @debate.claims.build(claim_params)
    @claim.user = current_user

    if @claim.save
      UserActivityService.record_claim_submitted(current_user, @claim)
      DebateTransitionService.record_new_claim(@claim.debate, current_user, @claim)

      respond_to do |format|
        format.turbo_stream
        format.html { redirect_to @debate }
      end
    else
      render "debates/show", status: :unprocessable_entity
    end
  end

  private

  def claim_params
    params.require(:claim).permit(:title,
                                :body,
                                :stance)
  end
end
