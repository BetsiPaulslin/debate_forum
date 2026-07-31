# test/controllers/replies_controller_test.rb

require "test_helper"

# ============================================
# REPLIES CONTROLLER TESTS
# ============================================

class RepliesControllerTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @user = users(:alice)
    @debate = debates(:discussion_debate)
    @claim = claims(:claim_5g_overhyped)
    sign_in @user
  end

  # ============================================
  # CREATE REPLY
  # ============================================

  test "should create reply" do
    uniq_reply_body = "This is a test reply #{Time.now.to_i}"
    reply_params = {
      reply: {
        body: uniq_reply_body,
        stance: "pro"
      }
    }

    assert_difference("Reply.count", 1) do
      post debate_claim_replies_path(@debate, @claim), params: reply_params
    end

    assert_redirected_to debate_path(@debate)
    assert_equal "Reply posted successfully!", flash[:notice]

    reply = Reply.where(body: uniq_reply_body).last
    assert_equal @user, reply.user
    assert_equal @claim, reply.claim
    assert_equal uniq_reply_body, reply.body
    assert_equal "pro", reply.stance
  end

  test "should create reply with turbo_stream format" do
    reply_params = {
      reply: {
        body: "Turbo reply",
        stance: "con"
      }
    }

    post debate_claim_replies_path(@debate, @claim),
         params: reply_params,
         headers: { "Accept" => "text/vnd.turbo-stream.html" }

    assert_response :success
    assert_equal "text/vnd.turbo-stream.html", response.media_type
  end

  test "should create nested reply" do
    parent_reply = replies(:reply_5g_disagree)
    uniq_reply_body = "Nested reply #{Time.now.to_i}"

    reply_params = {
      reply: {
        body: uniq_reply_body,
        stance: "pro",
        parent_id: parent_reply.id
      }
    }

    assert_difference("Reply.count", 1) do
      post debate_claim_replies_path(@debate, @claim), params: reply_params
    end

    reply = Reply.where(body: uniq_reply_body).last
    assert_equal parent_reply.id, reply.parent_id
    assert_equal uniq_reply_body, reply.body
  end

  test "should create nested reply with turbo_stream" do
    parent_reply = replies(:reply_5g_disagree)

    reply_params = {
      reply: {
        body: "Nested turbo reply",
        parent_id: parent_reply.id
      }
    }

    post debate_claim_replies_path(@debate, @claim),
         params: reply_params,
         headers: { "Accept" => "text/vnd.turbo-stream.html" }

    assert_response :success
    assert_equal "text/vnd.turbo-stream.html", response.media_type
  end

  test "should record user activity for root reply" do
    UserActivityService.expects(:record_reply).with(@user, instance_of(Reply)).once

    reply_params = {
      reply: {
        body: "Test reply",
        stance: "pro"
      }
    }

    post debate_claim_replies_path(@debate, @claim), params: reply_params
  end

  test "should record user activity for nested reply" do
    parent_reply = replies(:reply_5g_disagree)

    UserActivityService.expects(:record_nested_reply).with(@user, instance_of(Reply)).once

    reply_params = {
      reply: {
        body: "Nested reply",
        parent_id: parent_reply.id
      }
    }

    post debate_claim_replies_path(@debate, @claim), params: reply_params
  end

  test "should not create reply with invalid params" do
    reply_params = {
      reply: {
        body: "",
        stance: "pro"
      }
    }

    assert_no_difference("Reply.count") do
      post debate_claim_replies_path(@debate, @claim), params: reply_params
    end

    assert_redirected_to debate_path(@debate)
    assert_equal "Unable to post reply.", flash[:alert]
  end

  test "should not create reply when not authenticated" do
    sign_out @user

    reply_params = {
      reply: {
        body: "Test reply",
        stance: "pro"
      }
    }

    post debate_claim_replies_path(@debate, @claim), params: reply_params
    assert_redirected_to new_user_session_path
  end

  test "should handle missing debate" do
    reply_params = {
      reply: {
        body: "Test reply"
      }
    }

    post debate_claim_replies_path("invalid_id", @claim), params: reply_params
    assert_response :not_found
  end

  test "should handle missing claim" do
    reply_params = {
      reply: {
        body: "Test reply"
      }
    }

    post debate_claim_replies_path(@debate, "invalid_id"), params: reply_params
    assert_response :not_found
  end
end
