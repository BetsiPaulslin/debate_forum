# app/controllers/categories_controller.rb

class CategoriesController < ApplicationController
  before_action :authenticate_user!
  before_action :set_category, only: [ :edit, :update, :destroy ]

  def index
    @categories = Category.all
    respond_to do |format|
      format.html
      format.json { render json: { categories: @categories.map { |c| { id: c.id, name: c.name } } } }
    end
  end

  def new
    @category = Category.new
  end

  def create
    @category = Category.new(category_params)

    if @category.save!
      respond_to do |format|
        format.html { redirect_to categories_path, notice: "Category created successfully!" }
        format.json { render json: { success: true, category: @category, message: "Category created successfully!" }, status: :created }
      end
    else
      respond_to do |format|
        format.html { render :new, status: :unprocessable_entity }
        format.json { render json: { success: false, errors: @category.errors.full_messages }, status: :unprocessable_entity }
      end
    end
  end

  def edit
  end

  def update
    if @category.update(category_params)
      respond_to do |format|
        format.html { redirect_to categories_path, notice: "Category updated successfully!" }
        format.json { render json: { success: true, category: @category, message: "Category updated successfully!" } }
      end
    else
      respond_to do |format|
        format.html { render :edit, status: :unprocessable_entity }
        format.json { render json: { success: false, errors: @category.errors.full_messages }, status: :unprocessable_entity }
      end
    end
  end

  def destroy
    if @category.debates.exists?
      respond_to do |format|
        format.html { redirect_to categories_path, alert: "Cannot delete category with existing debates." }
        format.json { render json: { success: false, error: "Cannot delete category with existing debates." }, status: :unprocessable_entity }
      end
    else
      @category.destroy
      respond_to do |format|
        format.html { redirect_to categories_path, notice: "Category deleted successfully!" }
        format.json { render json: { success: true, message: "Category deleted successfully!" } }
      end
    end
  end

  private

  def set_category
    @category = Category.find(params[:id])
  end

  def category_params
    params.require(:category).permit(:name, :description)
  end

  def check_admin
    unless current_user.admin?
      respond_to do |format|
        format.html { redirect_to root_path, alert: "You are not authorized to perform this action." }
        format.json { render json: { success: false, error: "Unauthorized" }, status: :unauthorized }
      end
    end
  end
end
