# test/controllers/chat_controller_test.rb

require "test_helper"
require "mocha/minitest"

class ChatControllerTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  def setup
    @user = users(:alice)
    sign_in @user
  end

  # ============================================
  # CREATE (Send Message)
  # ============================================

  test "should send message and get response" do
    # Mock the OllamaService using Mocha
    OllamaService.stubs(:chat).returns({ "message" => { "content" => "This is a test response" } })

    post chat_path, params: { message: "Hello" }, as: :json
    assert_response :success
    json = JSON.parse(response.body)
    assert_includes json["response"], "test response"
  end

  test "should return error for empty message" do
    post chat_path, params: { message: "" }, as: :json
    assert_response :bad_request
    json = JSON.parse(response.body)
    assert_equal "Message cannot be empty", json["error"]
  end

  test "should return error when Ollama fails" do
    # Mock Ollama failure
    OllamaService.stubs(:chat).returns({ error: "Connection failed" })

    post chat_path, params: { message: "Hello" }, as: :json
    assert_response :service_unavailable
    json = JSON.parse(response.body)
    assert_equal "Connection failed", json["error"]
  end

  test "should require authentication" do
    sign_out
    post chat_path, params: { message: "Hello" }, as: :json
    assert_response :unauthorized
  end

  # ============================================
  # QUICK_ACTION
  # ============================================

  test "should handle debate quick action" do
    post chat_quick_path, params: { action_type: "debate" }, as: :json
    assert_response :success
    json = JSON.parse(response.body)
    assert_includes json["response"], "create a debate"
    assert_equal "create_debate", json["action"]
  end

  test "should handle category quick action" do
    post chat_quick_path, params: { action_type: "category" }, as: :json
    assert_response :success
    json = JSON.parse(response.body)
    assert_includes json["response"], "request a new category"
    assert_equal "request_category", json["action"]
  end

  test "should handle help quick action" do
    post chat_quick_path, params: { action_type: "help" }, as: :json
    assert_response :success
    json = JSON.parse(response.body)
    assert_includes json["response"], "help you with"
    assert_equal "help", json["action"]
  end

  test "should default to help for unknown action type" do
    post chat_quick_path, params: { action_type: "unknown" }, as: :json
    assert_response :success
    json = JSON.parse(response.body)
    assert_includes json["response"], "help you with"
    assert_equal "help", json["action"]
  end

  test "quick_action should require authentication" do
    sign_out
    post chat_quick_path, params: { action_type: "debate" }, as: :json
    assert_response :unauthorized
  end

  # ============================================
  # GENERATE_DEBATE
  # ============================================

  test "should generate debate with AI" do
    # Mock OllamaService with valid JSON response
    mock_response = {
      "message" => {
        "content" => '{"title": "AI Ethics Debate", "description": "A debate about AI ethics"}'
      }
    }

    OllamaService.stubs(:chat).returns(mock_response)

    post chat_generate_debate_path, params: {
      category: "Technology",
      topic: "AI Ethics",
      elaboration: "Focus on privacy",
      start_date: "now"
    }, as: :json

    assert_response :success
    json = JSON.parse(response.body)
    assert_equal "AI Ethics Debate", json["title"]
    assert_equal "A debate about AI ethics", json["description"]
    assert_not_nil json["starts_at"]
  end

  test "should generate debate with fallback when AI returns invalid JSON" do
    # Mock OllamaService with invalid response
    OllamaService.stubs(:chat).returns({ "message" => { "content" => "Invalid response" } })

    post chat_generate_debate_path, params: {
      category: "Technology",
      topic: "AI"
    }, as: :json

    assert_response :success
    json = JSON.parse(response.body)
    assert_equal "Invalid response", json["title"]  # Fallback uses topic
  end

  test "should handle Ollama error in generate_debate" do
    OllamaService.stubs(:chat).returns({ error: "Service unavailable" })

    post chat_generate_debate_path, params: {
      category: "Technology"
    }, as: :json

    assert_response :service_unavailable
    json = JSON.parse(response.body)
    assert_equal "Service unavailable", json["error"]
  end

  test "should calculate start date correctly" do
    mock_response = {
      "message" => {
        "content" => '{"title": "Test Debate", "description": "Test description"}'
      }
    }

    OllamaService.stubs(:chat).returns(mock_response)

    # Test "now" start date
    post chat_generate_debate_path, params: {
      category: "Technology",
      start_date: "now"
    }, as: :json

    json = JSON.parse(response.body)
    starts_at = Time.parse(json["starts_at"])
    assert_in_delta Time.current + 5.minutes, starts_at, 2.seconds
  end

  test "should require authentication for generate_debate" do
    sign_out
    post chat_generate_debate_path, params: { category: "Technology" }, as: :json
    assert_response :unauthorized
  end

  # ============================================
  # HELPERS
  # ============================================

  private

  def sign_out
    delete destroy_user_session_path
    follow_redirect!
  end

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
