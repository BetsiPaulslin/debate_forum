# test/models/debate_transition_test.rb

require "test_helper"

class DebateTransitionTest < ActiveSupport::TestCase
  def setup
    @transition = debate_transitions(:ai_debate_new)
  end

  test "should be valid" do
    assert @transition.valid?
  end

  test "requires debate" do
    @transition.debate = nil
    assert_not @transition.valid?
  end

  test "requires event_type" do
    @transition.event_type = nil
    assert_not @transition.valid?
  end

  test "requires title" do
    @transition.title = nil
    assert_not @transition.valid?
  end

  test "belongs to debate" do
    assert_respond_to @transition, :debate
  end

  test "belongs to actor (optional)" do
    assert_respond_to @transition, :actor
  end

  test "icon_name returns correct icon" do
    assert_equal "speaker-wave", @transition.icon_name
    assert_equal "hand-thumb-up", debate_transitions(:ai_debate_voting).icon_name
    assert_equal "star", debate_transitions(:ai_debate_verdict).icon_name
  end

  test "badge_label returns correct label" do
    assert_equal "New", @transition.badge_label
    assert_equal "Voting", debate_transitions(:ai_debate_voting).badge_label
    assert_equal "Verdict", debate_transitions(:ai_debate_verdict).badge_label
  end

  test "display_title returns correct title" do
    assert_equal "New debate published", @transition.display_title
    assert_equal "Voting opened", debate_transitions(:ai_debate_voting).display_title
    assert_equal "Verdict published", debate_transitions(:ai_debate_verdict).display_title
  end

  test "display_subtitle returns correct subtitle" do
    assert_equal "Should AI replace software engineers?", @transition.display_subtitle
    assert_includes debate_transitions(:ai_debate_voting).display_subtitle, "Voting now open"
  end

  test "group_date returns correct group" do
    transition = DebateTransition.new(created_at: Date.current)
    assert_equal "Today", transition.group_date

    transition = DebateTransition.new(created_at: Date.yesterday)
    assert_equal "Yesterday", transition.group_date

    transition = DebateTransition.new(created_at: 8.days.ago)
    assert_equal "Last Week", transition.group_date
  end
end
