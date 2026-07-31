# test/models/notification_test.rb

require "test_helper"

class NotificationTest < ActiveSupport::TestCase
  def setup
    @notification = notifications(:pending_reply_notification)
  end

  test "should be valid" do
    assert @notification.valid?
  end

  test "requires user" do
    @notification.user = nil
    assert_not @notification.valid?
  end

  test "requires category" do
    @notification.category = nil
    assert_not @notification.valid?
  end

  test "requires message" do
    @notification.message = nil
    assert_not @notification.valid?
  end

  test "belongs to user" do
    assert_respond_to @notification, :user
  end

  test "belongs to triggered_by (optional)" do
    assert_respond_to @notification, :triggered_by
  end

  test "belongs to notifiable (polymorphic)" do
    assert_respond_to @notification, :notifiable
  end

  test "read? returns true if read_at present" do
    notification = notifications(:verdict_notification)
    assert notification.read?
  end

  test "read? returns false if read_at nil" do
    assert_not @notification.read?
  end

  test "mark_as_read! sets read_at" do
    @notification.mark_as_read!
    assert_not_nil @notification.read_at
  end

  test "mark_as_unread! sets read_at to nil" do
    notification = notifications(:verdict_notification)
    notification.mark_as_unread!
    assert_nil notification.read_at
  end

  test "unread scope returns only unread" do
    unread = Notification.unread
    unread.each do |n|
      assert_nil n.read_at
    end
  end

  test "read scope returns only read" do
    read = Notification.read
    read.each do |n|
      assert_not_nil n.read_at
    end
  end

  test "pending_actions scope returns pending_reply and pending_vote" do
    pending = Notification.pending_actions
    pending.each do |n|
      assert_includes [ "pending_reply", "pending_vote" ], n.category
    end
  end

  test "pending_action? returns true for pending_reply" do
    notification = notifications(:pending_reply_notification)
    assert notification.pending_action?
  end

  test "pending_action? returns true for pending_vote" do
    notification = notifications(:pending_vote_notification)
    assert notification.pending_action?
  end

  test "pending_action? returns false for other categories" do
    notification = notifications(:reply_notification)
    assert_not notification.pending_action?
  end

  test "action_type returns reply for pending_reply" do
    notification = notifications(:pending_reply_notification)
    assert_equal "reply", notification.action_type
  end

  test "action_type returns vote for pending_vote" do
    notification = notifications(:pending_vote_notification)
    assert_equal "vote", notification.action_type
  end

  test "action_type returns nil for non-pending" do
    notification = notifications(:reply_notification)
    assert_nil notification.action_type
  end

  test "badge_label returns correct label" do
    assert_equal "Discussion", notifications(:pending_reply_notification).badge_label
    assert_equal "Voting", notifications(:pending_vote_notification).badge_label
    assert_equal "Verdict", notifications(:verdict_notification).badge_label
  end

  test "icon_name returns correct icon" do
    assert_equal "chat-bubble-oval-left-ellipsis", notifications(:pending_reply_notification).icon_name
    assert_equal "hand-thumb-up", notifications(:pending_vote_notification).icon_name
    assert_equal "document-text", notifications(:verdict_notification).icon_name
  end
end
