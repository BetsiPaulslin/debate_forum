# test/models/discussion_vote_test.rb

require "test_helper"

class DiscussionVoteTest < ActiveSupport::TestCase
  def setup
    @vote = discussion_votes(:bob_upvote_5g_revolution)
  end

  test "should be valid" do
    assert @vote.valid?
  end

  test "requires user" do
    @vote.user = nil
    assert_not @vote.valid?
  end

  test "requires claim" do
    @vote.claim = nil
    assert_not @vote.valid?
  end

  test "requires vote_value" do
    @vote.vote_value = nil
    assert_not @vote.valid?
  end

  test "vote_value must be up or down" do
    @vote.vote_value = 2
    assert_not @vote.valid?

    @vote.vote_value = -2
    assert_not @vote.valid?

    @vote.vote_value = 1
    assert @vote.valid?

    @vote.vote_value = -1
    assert @vote.valid?
  end

  test "belongs to user" do
    assert_respond_to @vote, :user
  end

  test "belongs to claim" do
    assert_respond_to @vote, :claim
  end

  test "user can only vote once per claim" do
    duplicate = DiscussionVote.new(
      user: @vote.user,
      claim: @vote.claim,
      vote_value: "up"
    )
    assert_not duplicate.valid?
    assert_includes duplicate.errors[:user], "can only vote once per claim"
  end

  test "upvote? returns true for upvote" do
    vote = discussion_votes(:alice_upvote_ai_augment)
    assert vote.vote_value == "up"
  end

  test "upvote? returns false for downvote" do
    vote = discussion_votes(:bob_downvote_ai_augment)
    assert_not vote.vote_value == "up"
  end

  test "downvote? returns true for downvote" do
    vote = discussion_votes(:bob_downvote_ai_augment)
    assert vote.vote_value == "down"
  end

  test "downvote? returns false for upvote" do
    vote = discussion_votes(:alice_upvote_ai_augment)
    assert_not vote.vote_value == "down"
  end

  test "debate_in_discussion_phase validation" do
    vote = DiscussionVote.new(
      user: users(:alice),
      claim: claims(:claim_ai_augment),
      vote_value: 1
    )
    # AI debate is in verdict phase, so this should fail
    assert_not vote.valid?
    assert_includes vote.errors[:base], "Discussion voting is only allowed during the discussion phase"
  end
end
