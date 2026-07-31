# app/controllers/categories_controller.rb

class CategoriesController < ApplicationController
  before_action :authenticate_user!, only: [ :create ]
  before_action :check_admin, only: [ :create ]

  def index
    @categories = Category.all
    respond_to do |format|
      format.html
      format.json { render json: { categories: @categories.map { |c| { id: c.id, name: c.name } } } }
    end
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

  private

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
