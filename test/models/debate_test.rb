# test/models/debate_test.rb

require "test_helper"

class DebateTest < ActiveSupport::TestCase
  def setup
    @debate = debates(:ai_debate)
  end

  test "should be valid" do
    assert @debate.valid?
  end

  test "requires title" do
    @debate.title = nil
    assert_not @debate.valid?
  end

  test "requires description" do
    @debate.description = nil
    assert_not @debate.valid?
  end

  test "requires category" do
    @debate.category = nil
    assert_not @debate.valid?
  end

  test "requires created_by" do
    @debate.created_by = nil
    assert_not @debate.valid?
  end

  test "belongs to category" do
    assert_respond_to @debate, :category
  end

  test "belongs to created_by" do
    assert_respond_to @debate, :created_by
  end

  test "has many claims" do
    assert_respond_to @debate, :claims
  end

  test "has many debate_participants" do
    assert_respond_to @debate, :debate_participants
  end

  test "has many participants through debate_participants" do
    assert_respond_to @debate, :participants
  end

  test "has many replies through claims" do
    assert_respond_to @debate, :replies
  end

  test "has many debate_transitions" do
    assert_respond_to @debate, :debate_transitions
  end

  test "discussion? returns true for discussion phase" do
    debate = debates(:discussion_debate)
    assert debate.discussion?
  end

  test "voting? returns true for voting phase" do
    debate = debates(:voting_debate)
    assert debate.voting?
  end

  test "verdict? returns true for verdict phase" do
    assert @debate.verdict?
  end

  test "upcoming? returns true for upcoming phase" do
    debate = debates(:mars_debate)
    assert debate.upcoming?
  end

  test "to_param returns slug" do
    assert_equal @debate.slug, @debate.to_param
  end

  test "participant_count returns number of participants" do
    assert_equal 4, @debate.participant_count
  end

  test "discussion_time_remaining returns nil when not discussion" do
    assert_nil @debate.discussion_time_remaining
  end

  test "discussion_time_remaining returns string when discussion" do
    debate = debates(:discussion_debate)
    assert debate.discussion_time_remaining.is_a?(String)
  end

  test "voting_time_remaining returns nil when not voting" do
    assert_nil @debate.voting_time_remaining
  end

  test "voting_time_remaining returns string when voting" do
    debate = debates(:voting_debate)
    assert debate.voting_time_remaining.is_a?(String)
  end

  test "with_tag scope filters debates by tag" do
    debates = Debate.with_tag("AI")
    assert debates.include?(@debate)
  end
end
