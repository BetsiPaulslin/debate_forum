# test/models/user_activity_test.rb

require "test_helper"

class UserActivityTest < ActiveSupport::TestCase
  def setup
    @activity = user_activities(:alice_created_debate)
  end

  test "should be valid" do
    assert @activity.valid?
  end

  test "requires user" do
    @activity.user = nil
    assert_not @activity.valid?
  end

  test "requires activity_type" do
    @activity.activity_type = nil
    assert_not @activity.valid?
  end

  test "requires title" do
    @activity.title = nil
    assert_not @activity.valid?
  end

  test "belongs to user" do
    assert_respond_to @activity, :user
  end

  test "belongs to source (polymorphic)" do
    assert_respond_to @activity, :source
  end

  test "recent scope orders by created_at desc" do
    activities = UserActivity.recent
    assert activities.first.created_at >= activities.last.created_at
  end

  test "today scope returns today's activities" do
    today = UserActivity.today
    today.each do |activity|
      assert activity.created_at.to_date == Date.current
    end
  end

  test "yesterday scope returns yesterday's activities" do
    yesterday = UserActivity.yesterday
    yesterday.each do |activity|
      assert activity.created_at.to_date == Date.yesterday
    end
  end

  test "icon_name returns correct icon" do
    assert_equal "plus-circle", user_activities(:alice_created_debate).icon_name
    assert_equal "document-text", user_activities(:bob_submitted_claim).icon_name
    assert_equal "chat-bubble-oval-left-ellipsis", user_activities(:alice_replied).icon_name
    assert_equal "hand-thumb-up", user_activities(:carol_voted).icon_name
    assert_equal "trophy", user_activities(:dave_won_debate).icon_name
  end

  test "display_text returns correct text" do
    assert_equal "You created debate \"Should AI replace software engineers?\"",
                 user_activities(:alice_created_debate).display_text
    assert_equal "You submitted a claim in \"Massive job displacement inevitable\"",
                 user_activities(:bob_submitted_claim).display_text
  end

  test "group_date returns Today for today" do
    activity = UserActivity.new(created_at: Time.current)
    assert_equal "Today", activity.group_date
  end

  test "group_date returns Yesterday for yesterday" do
    activity = UserActivity.new(created_at: 1.day.ago)
    assert_equal "Yesterday", activity.group_date
  end

  test "group_date returns Last Week for older" do
    activity = UserActivity.new(created_at: 8.days.ago)
    assert_equal "Last Week", activity.group_date
  end
end
