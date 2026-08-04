# test/models/final_vote_test.rb

require "test_helper"

class FinalVoteTest < ActiveSupport::TestCase
  def setup
    @vote = final_votes(:bob_final_vote_ai_drug_discovery)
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

  test "requires score" do
    @vote.score = nil
    assert_not @vote.valid?
  end

  test "score must be between 0 and 4" do
    @vote.score = 5
    assert_not @vote.valid?

    @vote.score = -1
    assert_not @vote.valid?

    @vote.score = 0
    assert @vote.valid?

    @vote.score = 4
    assert @vote.valid?
  end

  test "belongs to user" do
    assert_respond_to @vote, :user
  end

  test "belongs to claim" do
    assert_respond_to @vote, :claim
  end

  test "user can only vote once per claim" do
    duplicate = FinalVote.new(
      user: @vote.user,
      claim: @vote.claim,
      score: 3
    )
    assert_not duplicate.valid?
  end

  test "debate_in_voting_phase validation" do
    vote = FinalVote.new(
      user: users(:alice),
      claim: claims(:claim_ai_augment),
      score: 4
    )
    # AI debate is in verdict phase, so this should fail
    assert_not vote.valid?
    assert_includes vote.errors[:base], "Final voting is only allowed during the voting phase"
  end
end
