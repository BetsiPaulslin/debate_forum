class Admin::DebatesController < ApplicationController
  before_action :authenticate_user!
  before_action :require_admin, only: [ :new, :create ]
  before_action :set_debate, only: [ :edit, :show, :update, :destroy ]

  def new
    @debate = Debate.new
    @categories = Category.order(:name)
  end

  def create
    @debate = Debate.new(debate_params)
    @debate.created_by = current_user
    process_tags

    if @debate.save
      @debates_count = Debate.count
      UserActivityService.record_debate_created(current_user, @debate)
      DebateTransitionService.record_new_debate(@debate, current_user)
      respond_to do |format|
        format.turbo_stream
        format.html { redirect_to @debate, notice: "Debate created successfully." }
      end
    else
      @categories = Category.order(:name)
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    @categories = Category.order(:name)
  end

  def show
  end

  def update
    if @debate.update(debate_params)
      @new_debate = Debate.new
      @categories = Category.order(:name)

      respond_to do |format|
        format.turbo_stream
        format.html { redirect_to admin_debates_path, notice: "Debate updated." }
      end
    else
      respond_to do |format|
        format.turbo_stream { render :edit, status: :unprocessable_entity }
        format.html { render :edit, status: :unprocessable_entity }
      end
    end
  end

  def destroy
    if @debate.destroy
      @debates_count = Debate.count
      UserActivityService.record_debate_destroyed(current_user, @debate)
      respond_to do |format|
        format.turbo_stream
        format.html { redirect_to @debate, notice: "Debate destroyed successfully." }
      end
    else
      # render :index, status: :unprocessable_entity
    end
  end

  private

  def set_debate
    @debate = Debate.find(params[:id])
  end

  def process_tags
    return if params[:debate][:tags].blank?

    @debate.tags = params[:debate][:tags].split(", ")
  end

  def debate_params
    params.require(:debate).permit(
      :title,
      :description,
      :category_id,
      :phase,
      :starts_at,
      :discussion_duration,
      :voting_duration,
      tags: []
    )
  end
end
