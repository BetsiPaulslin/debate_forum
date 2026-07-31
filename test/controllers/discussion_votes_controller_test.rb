# test/controllers/discussion_votes_controller_test.rb

require "test_helper"

class DiscussionVotesControllerTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @user = users(:alice)
    @claim = claims(:claim_5g_revolution)
    @debate = debates(:discussion_debate)
    sign_in @user
  end

  # ============================================
  # POST /claims/:claim_id/discussion_vote (Create)
  # ============================================

  test "should create upvote" do
    # Remove existing vote if any
    DiscussionVote.where(user: @user, claim: @claim).destroy_all

    assert_difference("DiscussionVote.count", 1) do
      post debate_claim_discussion_vote_path(@debate, @claim), params: { discussion_vote: { vote_value: "up" } }
    end

    assert_redirected_to debate_path(@debate)
    assert_equal "Vote recorded!", flash[:notice]

    vote = DiscussionVote.where(user: @user, claim: @claim).last
    assert vote.up?
    assert_equal @user, vote.user
    assert_equal @claim, vote.claim
  end

  test "should create downvote" do
    DiscussionVote.where(user: @user, claim: @claim).destroy_all

    assert_difference("DiscussionVote.count", 1) do
      post debate_claim_discussion_vote_path(@debate, @claim), params: { discussion_vote: { vote_value: "down" } }
    end

    assert_redirected_to debate_path(@debate)
    assert_equal "Vote recorded!", flash[:notice]

    vote = DiscussionVote.where(user: @user, claim: @claim).last
    assert vote.down?
    assert_equal @user, vote.user
    assert_equal @claim, vote.claim
  end

  test "should create vote with turbo_stream format" do
    DiscussionVote.where(user: @user, claim: @claim).destroy_all

    post debate_claim_discussion_vote_path(@debate, @claim), 
         params: { discussion_vote: { vote_value: "up" } },
         headers: { "Accept" => "text/vnd.turbo-stream.html" }

    assert_response :success
    assert_equal "text/vnd.turbo-stream.html", response.media_type
  end

  test "should create vote with json format" do
    DiscussionVote.where(user: @user, claim: @claim).destroy_all

    post debate_claim_discussion_vote_path(@debate, @claim), 
         params: { discussion_vote: { vote_value: "up" } },
         as: :json

    assert_response :success
    json = response.parsed_body
    assert json["success"]
    assert_equal 1, json["vote_value"]
    assert_equal @claim.total_discussion_votes, json["total_votes"]
  end

  test "should not create duplicate vote" do
    # User already has a vote from fixtures
    assert_no_difference("DiscussionVote.count") do
      post debate_claim_discussion_vote_path(@debate, @claim), params: { discussion_vote: { vote_value: "up" } }
    end

    assert_redirected_to debate_path(@debate)
    assert_equal "User can only vote once per claim", flash[:alert]
  end

  test "should not create vote when debate is not in discussion phase" do
    @debate.update!(phase: "voting")
    DiscussionVote.where(user: @user, claim: @claim).destroy_all

    post debate_claim_discussion_vote_path(@debate, @claim), params: { discussion_vote: { vote_value: 1 } }

    assert_redirected_to debate_path(@debate)
    assert_equal "Vote value is not included in the list, Discussion voting is only allowed during the discussion phase", flash[:alert]
  end

  test "should redirect to sign in when not authenticated for create" do
    sign_out @user

    post debate_claim_discussion_vote_path(@debate, @claim), params: { discussion_vote: { vote_value: 1 } }
    assert_redirected_to new_user_session_path
  end

  test "should return 404 when claim not found for create" do
    post debate_claim_discussion_vote_path(@debate, "invalid_id"), params: { discussion_vote: { vote_value: 1 } }
    assert_response :not_found
  end

  # ============================================
  # PATCH /claims/:claim_id/discussion_vote (Update)
  # ============================================

  test "should update vote from upvote to downvote" do
    # Ensure user has an upvote
    vote = DiscussionVote.find_or_create_by(user: @user, claim: @claim) do |v|
      v.vote_value = "up"
    end

    patch debate_claim_discussion_vote_path(@debate, @claim), params: { discussion_vote: { vote_value: "down" } }

    assert_redirected_to debate_path(@debate)
    assert_equal "Vote updated!", flash[:notice]
    
    vote.reload
    assert vote.down?
  end

  test "should update vote with turbo_stream format" do
    vote = DiscussionVote.find_or_create_by(user: @user, claim: @claim) { |v| v.vote_value = "up" }

    patch debate_claim_discussion_vote_path(@debate, @claim), 
          params: { discussion_vote: { vote_value: "down" } },
          headers: { "Accept" => "text/vnd.turbo-stream.html" }

    assert_response :success
    assert_equal "text/vnd.turbo-stream.html", response.media_type
  end

  test "should update vote with json format" do
    vote = DiscussionVote.find_or_create_by(user: @user, claim: @claim) { |v| v.vote_value = 1 }

    patch debate_claim_discussion_vote_path(@debate, @claim), 
          params: { discussion_vote: { vote_value: -1 } },
          as: :json

    assert_response :success
    json = response.parsed_body
    assert json["success"]
    assert_equal -1, json["vote_value"]
  end

  test "should not update if user has no vote" do
    DiscussionVote.where(user: @user, claim: @claim).destroy_all

    patch debate_claim_discussion_vote_path(@debate, @claim), params: { discussion_vote: { vote_value: 1 } }

    assert_redirected_to debate_path(@debate)
    assert_equal "You haven't voted on this claim.", flash[:alert]
  end

  test "should redirect to sign in when not authenticated for update" do
    sign_out @user

    patch debate_claim_discussion_vote_path(@debate, @claim), params: { discussion_vote: { vote_value: 1 } }
    assert_redirected_to new_user_session_path
  end

  # ============================================
  # DELETE /claims/:claim_id/discussion_vote (Destroy)
  # ============================================

  test "should remove vote" do
    DiscussionVote.find_or_create_by(user: @user, claim: @claim) { |v| v.vote_value = 1 }

    assert_difference("DiscussionVote.count", -1) do
      delete debate_claim_discussion_vote_path(@debate, @claim)
    end

    assert_redirected_to debate_path(@debate)
    assert_equal "Vote removed!", flash[:notice]
  end

  test "should remove vote with turbo_stream format" do
    DiscussionVote.find_or_create_by(user: @user, claim: @claim) { |v| v.vote_value = 1 }

    delete debate_claim_discussion_vote_path(@debate, @claim), headers: { "Accept" => "text/vnd.turbo-stream.html" }

    assert_response :success
    assert_equal "text/vnd.turbo-stream.html", response.media_type
  end

  test "should remove vote with json format" do
    DiscussionVote.find_or_create_by(user: @user, claim: @claim) { |v| v.vote_value = 1 }

    delete debate_claim_discussion_vote_path(@debate, @claim), as: :json

    assert_response :success
    json = response.parsed_body
    assert json["success"]
    assert_equal @claim.total_discussion_votes, json["total_votes"]
  end

  test "should not remove if user has no vote" do
    DiscussionVote.where(user: @user, claim: @claim).destroy_all

    delete debate_claim_discussion_vote_path(@debate, @claim)

    assert_redirected_to debate_path(@debate)
    assert_equal "You haven't voted on this claim.", flash[:alert]
  end

  test "should redirect to sign in when not authenticated for destroy" do
    sign_out @user

    delete debate_claim_discussion_vote_path(@debate, @claim)
    assert_redirected_to new_user_session_path
  end

  # ============================================
  # Integration Tests
  # ============================================

  test "should create upvote, update to downvote, then remove" do
    DiscussionVote.where(user: @user, claim: @claim).destroy_all

    # Create upvote
    post debate_claim_discussion_vote_path(@debate, @claim), params: { discussion_vote: { vote_value: "up" } }
    assert_response :redirect
    assert DiscussionVote.exists?(user: @user, claim: @claim, vote_value: "up")

    # Update to downvote
    patch debate_claim_discussion_vote_path(@debate, @claim), params: { discussion_vote: { vote_value: "down" } }
    assert_response :redirect
    assert DiscussionVote.exists?(user: @user, claim: @claim, vote_value: "down")

    # # Remove vote
    delete debate_claim_discussion_vote_path(@debate, @claim)
    assert_response :redirect
    assert_not DiscussionVote.exists?(user: @user, claim: @claim)
  end

  test "should show vote count updates" do
    DiscussionVote.where(user: @user, claim: @claim).destroy_all
    initial_count = @claim.total_discussion_votes

    post debate_claim_discussion_vote_path(@debate, @claim), params: { discussion_vote: { vote_value: "up" } }
    @claim.reload
    assert_equal initial_count + 1, @claim.total_discussion_votes

    patch debate_claim_discussion_vote_path(@debate, @claim), params: { discussion_vote: { vote_value: "down" } }
    @claim.reload
    assert_equal initial_count - 1, @claim.total_discussion_votes  # 1 -> -1 = 0 change

    delete debate_claim_discussion_vote_path(@debate, @claim)
    @claim.reload
    assert_equal initial_count, @claim.total_discussion_votes
  end

  test "should show upvote button as active when user upvoted" do
    DiscussionVote.find_or_create_by(user: @user, claim: @claim) { |v| v.vote_value = 1 }

    get debate_path(@debate)
    assert_response :success
    # Check that upvote button has active class
    assert_select "svg.text-gold", count: 1
  end

  test "should show downvote button as active when user downvoted" do
    DiscussionVote.find_or_create_by(user: @user, claim: @claim) { |v| v.vote_value = -1 }

    get debate_path(@debate)
    assert_response :success
    # Check that downvote button has active class
    assert_select "svg.text-danger", count: 1
  end

  # ============================================
  # Authorization Tests
  # ============================================

  test "should not allow voting on someone else's behalf" do
    other_user = users(:bob)
    sign_in other_user

    post debate_claim_discussion_vote_path(@debate, @claim), params: { discussion_vote: { vote_value: 1 } }

    vote = DiscussionVote.last
    assert_equal other_user, vote.user
    assert_not_equal @user, vote.user
  end
end