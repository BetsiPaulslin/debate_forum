# test/controllers/debate_participants_controller_test.rb

require "test_helper"

class DebateParticipantsControllerTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @user = users(:alice)
    @debate = debates(:opensource_debate)
    sign_in @user
  end

  # ============================================
  # POST /debates/:id/participant (Join)
  # ============================================

  test "should join debate" do
    # Remove existing participant if any
    DebateParticipant.where(user: @user, debate: @debate).destroy_all

    assert_difference("DebateParticipant.count", 1) do
      post join_debate_path(@debate)
    end

    assert_redirected_to @debate
    assert_equal "You've joined the debate!", flash[:notice]
  end

  test "should join debate with turbo_stream format" do
    DebateParticipant.where(user: @user, debate: @debate).destroy_all

    post join_debate_path(@debate), headers: { "Accept" => "text/vnd.turbo-stream.html" }
    
    assert_response :success
    assert_equal "text/vnd.turbo-stream.html", response.media_type
  end

  test "should record user activity when joining" do
    # Stub the service
    UserActivityService.stubs(:record_debate_joined).returns(true)
    
    DebateParticipant.where(user: @user, debate: @debate).destroy_all

    UserActivityService.expects(:record_debate_joined).with(@user, @debate).once
    
    post join_debate_path(@debate)
  end

  test "should not join if already participating" do
    # Create participant first
    DebateParticipant.find_or_create_by(user: @user, debate: @debate)

    assert_no_difference("DebateParticipant.count") do
      post join_debate_path(@debate)
    end

    assert_redirected_to @debate
    assert_equal "Unable to join debate.", flash[:alert]
  end

  test "should redirect to sign in when not authenticated for join" do
    sign_out @user

    post join_debate_path(@debate)
    assert_redirected_to new_user_session_path
  end

  test "should raise error when debate not found for join" do
    post join_debate_path(-1)
    assert_response :not_found
  end

  # ============================================
  # DELETE /debates/:id/participant (Leave)
  # ============================================

  test "should leave debate" do
    DebateParticipant.find_or_create_by(user: @user, debate: @debate)

    assert_difference("DebateParticipant.count", -1) do
      delete leave_debate_path(@debate)
    end

    assert_redirected_to @debate
    assert_equal "You've left the debate.", flash[:notice]
  end

  test "should leave debate with turbo_stream format" do
    DebateParticipant.find_or_create_by(user: @user, debate: @debate)

    delete leave_debate_path(@debate), headers: { "Accept" => "text/vnd.turbo-stream.html" }
    
    assert_response :success
    assert_equal "text/vnd.turbo-stream.html", response.media_type
  end

  test "should not leave if not participating" do
    # Use a different user who is not participating
    other_user = users(:carol)
    sign_in other_user

    # Ensure other_user is not participating
    DebateParticipant.where(user: other_user, debate: @debate).destroy_all

    assert_no_difference("DebateParticipant.count") do
      delete leave_debate_path(@debate)
    end

    assert_redirected_to @debate
    assert_equal "Unable to leave debate.", flash[:alert]
  end

  test "should redirect to sign in when not authenticated for leave" do
    sign_out @user

    delete leave_debate_path(@debate)
    assert_redirected_to new_user_session_path
  end

  test "should raise error when debate not found for leave" do
    delete leave_debate_path(-1)
    assert_response :not_found
  end

  # ============================================
  # Integration Tests
  # ============================================

  test "should join and then leave debate" do
    # Ensure not participating
    DebateParticipant.where(user: @user, debate: @debate).destroy_all

    # Join
    post join_debate_path(@debate)
    assert_redirected_to @debate
    assert DebateParticipant.exists?(user: @user, debate: @debate)

    # Leave
    delete leave_debate_path(@debate)
    assert_redirected_to @debate
    assert_not DebateParticipant.exists?(user: @user, debate: @debate)
  end

  test "should show join button when not participating" do
    DebateParticipant.where(user: @user, debate: @debate).destroy_all

    get debate_path(@debate)
    assert_response :success
    assert_select "button", text: /Join/i
  end

  test "should show leave button when participating" do
    DebateParticipant.find_or_create_by(user: @user, debate: @debate)

    get debate_path(@debate)
    assert_response :success
    assert_select "button", text: /Leave/i
  end
end