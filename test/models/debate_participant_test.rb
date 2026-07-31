# test/models/debate_participant_test.rb

require "test_helper"

class DebateParticipantTest < ActiveSupport::TestCase
  def setup
    @participant = debate_participants(:alice_ai_participant)
  end

  test "should be valid" do
    assert @participant.valid?
  end

  test "requires user" do
    @participant.user = nil
    assert_not @participant.valid?
  end

  test "requires debate" do
    @participant.debate = nil
    assert_not @participant.valid?
  end

  test "belongs to user" do
    assert_respond_to @participant, :user
  end

  test "belongs to debate" do
    assert_respond_to @participant, :debate
  end

  test "user can only participate once per debate" do
    duplicate = DebateParticipant.new(
      user: @participant.user,
      debate: @participant.debate
    )
    assert_not duplicate.valid?
  end
end
