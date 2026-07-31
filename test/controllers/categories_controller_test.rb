# test/controllers/categories_controller_test.rb

require "test_helper"

class CategoriesControllerTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  def setup
    @admin = users(:dave)
    @user = users(:alice)
    @category = categories(:technology)
  end

  # ============================================
  # INDEX
  # ============================================

  test "should get index" do
    get categories_path
    assert_response :success
  end

  test "should get index as json" do
    get categories_path, as: :json
    assert_response :success
    json = JSON.parse(response.body)
    assert_includes json["categories"].map { |c| c["name"] }, "Technology"
  end

  # ============================================
  # CREATE
  # ============================================

  test "should create category as admin" do
    sign_in @admin
    assert_difference "Category.count", 1 do
      post categories_path, params: {
        category: {
          name: "New Category",
          description: "Description of new category"
        }
      }
    end
    assert_redirected_to categories_path
    assert_equal "Category created successfully!", flash[:notice]
  end

  test "should create category as admin with json" do
    sign_in @admin
    assert_difference "Category.count", 1 do
      post categories_path, params: {
        category: {
          name: "New Category",
          description: "Description of new category"
        }
      }, as: :json
    end
    assert_response :created
    json = JSON.parse(response.body)
    assert json["success"]
    assert_equal "New Category", json["category"]["name"]
  end

  test "should not create category as non-admin" do
    sign_in @user
    assert_no_difference "Category.count" do
      post categories_path, params: {
        category: { name: "New Category" }
      }
    end
    assert_redirected_to root_path
    assert_equal "You are not authorized to perform this action.", flash[:alert]
  end

  test "should not create category when not signed in" do
    assert_no_difference "Category.count" do
      post categories_path, params: {
        category: { name: "New Category" }
      }
    end
    assert_redirected_to new_user_session_path
  end

  test "should not create category with invalid data" do
    sign_in @admin
    assert_no_difference "Category.count" do
      post categories_path, params: {
        category: { name: "" }
      }
    end
    assert_response :unprocessable_entity
  end

  test "should not create category with duplicate name" do
    sign_in @admin
    existing = categories(:technology)
    assert_no_difference "Category.count" do
      post categories_path, params: {
        category: { name: existing.name }
      }
    end
    assert_response :unprocessable_entity
  end

  # ============================================
  # HELPERS
  # ============================================

  private

  def sign_in(user)
    post new_user_session_path, params: {
      user: {
        email: user.email,
        password: "Password123!"
      }
    }
    follow_redirect!
  end
end
