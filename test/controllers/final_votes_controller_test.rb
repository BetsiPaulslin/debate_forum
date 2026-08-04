# test/controllers/final_votes_controller_test.rb

require "test_helper"

class FinalVotesControllerTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @user = users(:alice)
    @debate = debates(:voting_debate)
    @claim = claims(:claim_ai_interpretability)
    sign_in @user
  end

  test "should submit votes" do
    FinalVote.where(claim: @claim, user: @user).last.destroy
    votes_params = {
      votes: {
        @claim.id => { score: "excellent" }
      }
    }

    assert_difference("FinalVote.count", 1) do
      post debate_final_votes_path(@debate), params: votes_params
    end

    assert_redirected_to @debate
    assert_equal "Votes submitted.", flash[:notice]
  end

  # test "should update existing vote" do
  #   FinalVote.create!(user: @user, claim: @claim, score: 2)

  #   votes_params = {
  #     votes: {
  #       @claim.id => { score: 5 }
  #     }
  #   }

  #   assert_no_difference("FinalVote.count") do
  #     post debate_final_votes_path(@debate), params: votes_params
  #   end

  #   vote = FinalVote.find_by(user: @user, claim: @claim)
  #   assert_equal 5, vote.score
  # end

  test "should not submit votes when not authenticated" do
    sign_out @user

    votes_params = {
      votes: {
        @claim.id => { score: 4 }
      }
    }

    post debate_final_votes_path(@debate), params: votes_params
    assert_redirected_to new_user_session_path
  end

  test "should handle empty votes params" do
    post debate_final_votes_path(@debate), params: { votes: {} }
    assert_redirected_to @debate
    assert_equal "Votes submitted.", flash[:notice]
  end

  test "should handle invalid vote score" do
    votes_params = {
      votes: {
        @claim.id => { score: 10 }
      }
    }

    post debate_final_votes_path(@debate), params: votes_params

    assert_redirected_to @debate
    assert flash[:alert].present?
  end

  test "should handle invalid vote score with turbo" do
    votes_params = {
      votes: {
        @claim.id => { score: 10 }
      }
    }

    post debate_final_votes_path(@debate),
         params: votes_params,
         headers: { "Accept" => "text/vnd.turbo-stream.html" }

    assert_response :unprocessable_entity
    assert_match /toast/, response.body
  end

  test "should handle missing debate" do
    votes_params = {
      votes: {
        @claim.id => { score: "excellent" }
      }
    }

    post debate_final_votes_path("invalid_id"), params: votes_params
    assert_response :not_found
  end

  test "should handle multiple votes" do
    FinalVote.destroy_all
    claim2 = Claim.create!(
      id: "550e8400-e29b-41d4-a716-446655440099",
      debate: @debate,
      user: users(:bob),
      title: "AI will create new jobs",
      body: "New roles will emerge",
      stance: "pro"
    )

    votes_params = {
      votes: {
        @claim.id => { score: "excellent" },
        claim2.id => { score: "good" }
      }
    }

    assert_difference("FinalVote.count", 2) do
      post debate_final_votes_path(@debate), params: votes_params
    end

    assert_redirected_to @debate
    assert_equal "Votes submitted.", flash[:notice]
  end

  test "should handle transaction rollback" do
    initial_count = FinalVote.count

    votes_params = {
      votes: {
        @claim.id => { score: nil }
      }
    }

    post debate_final_votes_path(@debate), params: votes_params

    assert_equal initial_count, FinalVote.count
  end
end
