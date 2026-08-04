# test/models/moderation_report_test.rb

require "test_helper"

class ModerationReportTest < ActiveSupport::TestCase
  def setup
    @report = moderation_reports(:pending_report)
  end

  test "should be valid" do
    assert @report.valid?
  end

  test "requires reason" do
    @report.reason = nil
    assert_not @report.valid?
  end

  test "requires status" do
    @report.status = nil
    assert_not @report.valid?
  end

  test "requires reporter" do
    @report.reporter = nil
    assert_not @report.valid?
  end

  test "requires reported_user" do
    @report.reported_user = nil
    assert_not @report.valid?
  end

  test "belongs to reporter" do
    assert_respond_to @report, :reporter
  end

  test "belongs to moderator (optional)" do
    assert_respond_to @report, :moderator
  end

  test "belongs to reported_user" do
    assert_respond_to @report, :reported_user
  end

  test "belongs to reportable (polymorphic)" do
    assert_respond_to @report, :reportable
  end

  test "resolve! updates status and action" do
    moderator = users(:dave)
    @report.resolve!("warn_user", moderator.id, "User warned")

    assert_equal "resolved", @report.status
    assert_equal "warn_user", @report.action_taken
    assert_equal moderator.id, @report.moderator_id
    assert_not_nil @report.resolved_at
  end

  test "reported_by_ai? returns true if reporter is AI" do
    ai_report = moderation_reports(:ai_resolved_report)
    assert ai_report.reported_by_ai?
  end

  test "reported_by_ai? returns false if reporter is not AI" do
    assert_not @report.reported_by_ai?
  end

  test "reported_by_user? returns true if reporter is not AI" do
    assert @report.reported_by_user?
  end

  test "resolved_by_ai? returns true if moderator is AI" do
    ai_report = moderation_reports(:ai_resolved_report)
    assert ai_report.resolved_by_ai?
  end

  test "resolved_by_user? returns true if moderator is not AI" do
    resolved = moderation_reports(:resolved_report)
    assert resolved.resolved_by_user?
  end

  test "needs_human_review? returns true for pending" do
    assert @report.needs_human_review?
  end

  test "needs_human_review? returns true for low confidence" do
    report = moderation_reports(:ai_reviewed_report)
    report.ai_confidence_action = 0.6
    assert report.needs_human_review?
  end

  test "needs_human_review? returns false for high confidence" do
    report = moderation_reports(:ai_reviewed_report)
    report.ai_confidence_action = 0.9
    assert_not report.needs_human_review?
  end

  test "high_confidence? returns true if score >= 0.85" do
    report = moderation_reports(:ai_resolved_report)
    assert report.high_confidence?
  end

  test "medium_confidence? returns true if score between 0.7 and 0.85" do
    report = ModerationReport.new(ai_confidence_score: 0.75)
    assert report.medium_confidence?
  end

  test "low_confidence? returns true if score < 0.7" do
    report = ModerationReport.new(ai_confidence_score: 0.5)
    assert report.low_confidence?
  end

  test "content_preview returns truncated body" do
    assert @report.content_preview.is_a?(String)
  end

  test "content_title returns title" do
    assert_equal "Massive job displacement inevitable", @report.content_title
  end
end
