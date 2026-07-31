# test/models/claim_test.rb

require "test_helper"

class ClaimTest < ActiveSupport::TestCase
  def setup
    @claim = claims(:claim_ai_augment)
  end

  test "should be valid" do
    assert @claim.valid?
  end

  test "requires title" do
    @claim.title = nil
    assert_not @claim.valid?
  end

  test "requires body" do
    @claim.body = nil
    assert_not @claim.valid?
  end

  test "requires stance" do
    @claim.stance = nil
    assert_not @claim.valid?
  end

  test "belongs to debate" do
    assert_respond_to @claim, :debate
  end

  test "belongs to user" do
    assert_respond_to @claim, :user
  end

  test "has many replies" do
    assert_respond_to @claim, :replies
  end

  test "has many discussion_votes" do
    assert_respond_to @claim, :discussion_votes
  end

  test "has many final_votes" do
    assert_respond_to @claim, :final_votes
  end

  test "total_votes returns sum of discussion votes" do
    claim = claims(:claim_ai_augment)
    assert_equal 2, claim.total_discussion_votes
  end

  test "total_discussion_votes returns 0 if no votes" do
    claim = claims(:claim_mars_necessary)
    assert_equal 0, claim.total_discussion_votes
  end

  test "user_vote returns user's vote" do
    user = users(:alice)
    vote = @claim.user_vote(user)
    assert_not_nil vote
    assert_equal "up", vote.vote_value
  end


  test "user_vote_value returns vote value" do
    user = users(:alice)
    claim = claims(:claim_ai_augment)
    assert_equal 1, claim.user_vote_value(user)
  end

  test "user_vote returns nil if user hasn't voted" do
    user = users(:ai_user)
    claim = claims(:claim_ai_augment)
    assert_nil claim.user_vote(user)
  end

  test "user_vote_value returns 0 if no vote" do
    user = users(:ai_user)
    claim = claims(:claim_ai_augment)
    assert_equal 0, claim.user_vote_value(user)
  end

  test "upvotes_count returns number of upvotes" do
    claim = claims(:claim_ai_augment)
    assert_equal 3, claim.upvotes_count
  end

  test "downvotes_count returns number of downvotes" do
    claim = claims(:claim_ai_augment)
    assert_equal 1, claim.downvotes_count
  end

  test "reply_count returns number of replies" do
    claim = claims(:claim_ai_augment)
    assert_equal 4, claim.reply_count
  end
end
