# test/controllers/claims_controller_test.rb

require "test_helper"

class ClaimsControllerTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  def setup
    @user = users(:alice)
    @debate = debates(:discussion_debate)
    sign_in @user
  end

  # ============================================
  # CREATE
  # ============================================

  test "should create claim successfully" do
    assert_difference "Claim.count", 1 do
      post debate_claims_path(@debate), params: {
        claim: {
          title: "Test Claim Title",
          body: "This is a test claim body.",
          stance: "pro"
        }
      }, as: :turbo_stream
    end

    assert_response :success
    assert_equal Mime[:turbo_stream].to_s, response.media_type
  end

  test "should create claim and record user activity" do
    UserActivityService.expects(:record_claim_submitted).with(@user, instance_of(Claim)).once

    post debate_claims_path(@debate), params: {
      claim: {
        title: "Test Claim",
        body: "Test body",
        stance: "pro"
      }
    }, as: :turbo_stream

    assert_response :success
  end

  test "should create claim and record debate transition" do
    DebateTransitionService.expects(:record_new_claim).with(@debate, @user, instance_of(Claim)).once

    post debate_claims_path(@debate), params: {
      claim: {
        title: "Test Claim",
        body: "Test body",
        stance: "pro"
      }
    }, as: :turbo_stream

    assert_response :success
  end

  test "should respond with turbo stream on turbo request" do
    post debate_claims_path(@debate), params: {
      claim: {
        title: "Test Claim",
        body: "Test body",
        stance: "pro"
      }
    }, as: :turbo_stream

    assert_response :success
    assert_equal "text/vnd.turbo-stream.html", @response.media_type
  end

  test "should require authentication" do
    sign_out
    post debate_claims_path(@debate), params: {
      claim: {
        title: "Test Claim",
        body: "Test body",
        stance: "pro"
      }
    }, as: :json

    assert_response :unauthorized
  end

  test "should not create claim with invalid data" do
    assert_no_difference "Claim.count" do
      post debate_claims_path(@debate), params: {
        claim: {
          title: "",
          body: "",
          stance: ""
        }
      }, as: :turbo_stream
    end

    assert_response :unprocessable_entity
  end

  test "should not create claim if debate not found" do
    assert_no_difference "Claim.count" do
      post debate_claims_path(999), params: {
        claim: {
          title: "Test Claim",
          body: "Test body",
          stance: "pro"
        }
      }, as: :turbo_stream
    end

    assert_response :not_found
  end

  test "should create pro stance claim" do
    unique_title = "Pro Claim #{Time.current.to_i}"
    post debate_claims_path(@debate), params: {
      claim: {
        title: unique_title,
        body: "This is a pro stance.",
        stance: "pro"
      }
    }, as: :turbo_stream

    assert_response :success
    claim = Claim.find_by(title: unique_title)
    assert_equal "pro", claim.stance
    assert_equal @user, claim.user
    assert_equal @debate, claim.debate
  end

  test "should create con stance claim" do
    unique_title = "Con Claim #{Time.current.to_i}"
    post debate_claims_path(@debate), params: {
      claim: {
        title: unique_title,
        body: "This is a con stance.",
        stance: "con"
      }
    }, as: :turbo_stream

    assert_response :success
    claim = Claim.find_by(title: unique_title)
    assert_equal "con", claim.stance
    assert_equal @user, claim.user
    assert_equal @debate, claim.debate
  end

  test "should handle turbo stream response format" do
    post debate_claims_path(@debate), params: {
      claim: {
        title: "Turbo Claim",
        body: "Turbo body",
        stance: "pro"
      }
    }, as: :turbo_stream

    assert_response :success
    assert_equal "text/vnd.turbo-stream.html", response.media_type
  end

  test "should render debate show on error" do
    post debate_claims_path(@debate), params: {
      claim: {
        title: "",
        body: "Body only",
        stance: ""
      }
    }, as: :html

    assert_response :unprocessable_entity
  end

  # ============================================
  # HELPER TESTS
  # ============================================

  test "should not create claim with missing title" do
    assert_no_difference "Claim.count" do
      post debate_claims_path(@debate), params: {
        claim: {
          title: "",
          body: "Valid body",
          stance: "pro"
        }
      }, as: :turbo_stream
    end

    assert_response :unprocessable_entity
  end

  test "should not create claim with missing body" do
    assert_no_difference "Claim.count" do
      post debate_claims_path(@debate), params: {
        claim: {
          title: "Valid title",
          body: "",
          stance: "pro"
        }
      }, as: :turbo_stream
    end

    assert_response :unprocessable_entity
  end

  test "should not create claim with missing stance" do
    assert_no_difference "Claim.count" do
      post debate_claims_path(@debate), params: {
        claim: {
          title: "Valid title",
          body: "Valid body",
          stance: ""
        }
      }, as: :turbo_stream
    end

    assert_response :unprocessable_entity
  end

  test "should create claim with valid attributes" do
    assert_difference "Claim.count", 1 do
      post debate_claims_path(@debate), params: {
        claim: {
          title: "Valid Title",
          body: "Valid Body",
          stance: "pro"
        }
      }, as: :turbo_stream
    end

    assert_response :success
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
