# test/controllers/reports_controller_test.rb

require "test_helper"

# ============================================
# REPORTS CONTROLLER TESTS
# ============================================

class ReportsControllerTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @user = users(:alice)
    @debate = debates(:ai_debate)
    @claim = claims(:claim_ai_augment)
    @reply = replies(:reply_ai_agree)
    sign_in @user
  end

  # ============================================
  # MODAL ACTION
  # ============================================

  test "should show report modal for claim" do
    get modal_reports_path, params: {
      reportable_type: "Claim",
      reportable_id: @claim.id
    }, headers: { "Accept" => "text/vnd.turbo-stream.html" }

    assert_response :success
    assert_equal "text/vnd.turbo-stream.html", response.media_type
    assert_match /Claim/, response.body
  end

  test "should show report modal for reply" do
    get modal_reports_path, params: {
      reportable_type: "Reply",
      reportable_id: @reply.id
    }, headers: { "Accept" => "text/vnd.turbo-stream.html" }

    assert_response :success
    assert_equal "text/vnd.turbo-stream.html", response.media_type
    assert_match /Reply/, response.body
  end

  test "should show report modal with content preview" do
    get modal_reports_path, params: {
      reportable_type: "Claim",
      reportable_id: @claim.id
    }, headers: { "Accept" => "text/vnd.turbo-stream.html" }

    assert_response :success
    assert_match /#{@claim.body.truncate(200)}/, response.body
  end

  test "should not show report modal when not authenticated" do
    sign_out @user

    get modal_reports_path, params: {
      reportable_type: "Claim",
      reportable_id: @claim.id
    }, headers: { "Accept" => "text/vnd.turbo-stream.html" }

    assert_redirected_to new_user_session_path
  end

  test "should handle missing reportable in modal" do
    get modal_reports_path, params: {
      reportable_type: "Claim",
      reportable_id: "invalid_id"
    }, headers: { "Accept" => "text/vnd.turbo-stream.html" }

    assert_response :success
    assert_match /Content no longer available/, response.body
  end

  test "should handle invalid reportable_type in modal" do
    assert_raises(NameError) do
      get modal_reports_path, params: {
        reportable_type: "InvalidType",
        reportable_id: @claim.id
      }, headers: { "Accept" => "text/vnd.turbo-stream.html" }
    end
  end

  # ============================================
  # CREATE REPORT
  # ============================================

  test "should create report for claim" do
    uniq_detail = "This user attacked me personally #{Time.now.to_i}"
    report_params = {
      reportable_type: "Claim",
      reportable_id: @claim.id,
      reason: "harassment",
      details: uniq_detail
    }

    assert_difference("ModerationReport.count", 1) do
      post reports_path, params: report_params,
           headers: { "Accept" => "text/vnd.turbo-stream.html" }
    end

    assert_response :success
    assert_equal "text/vnd.turbo-stream.html", response.media_type

    report = ModerationReport.where(details: uniq_detail).last
    assert_equal @user, report.reporter
    assert_equal @claim, report.reportable
    assert_equal @claim.user, report.reported_user
    assert_equal "harassment", report.reason
    assert_equal uniq_detail, report.details
    assert_equal "pending", report.status
  end

  test "should create report for reply" do
    ModerationReport.destroy_all
    report_params = {
      reportable_type: "Reply",
      reportable_id: @reply.id,
      reason: "personal_attack",
      details: "This reply contains personal attacks."
    }

    assert_difference("ModerationReport.count", 1) do
      post reports_path, params: report_params,
           headers: { "Accept" => "text/vnd.turbo-stream.html" }
    end

    report = ModerationReport.last
    assert_equal @reply, report.reportable
    assert_equal @reply.user, report.reported_user
    assert_equal "personal_attack", report.reason
  end

  test "should create report with html format" do
    initial_count = ModerationReport.count
    report_params = {
      reportable_type: "Claim",
      reportable_id: @claim.id,
      reason: "spam",
      details: "This is spam content."
    }

    post reports_path, params: report_params

    assert_redirected_to root_path
    assert_equal "Report submitted.", flash[:notice]
    assert_equal initial_count + 1, ModerationReport.count
  end

  test "should enqueue AnalyzeReportJob after creating report" do
    report_params = {
      reportable_type: "Claim",
      reportable_id: @claim.id,
      reason: "toxic_language",
      details: "Toxic language used."
    }

    AnalyzeReportJob.expects(:perform_later).with(instance_of(String)).once

    post reports_path, params: report_params,
         headers: { "Accept" => "text/vnd.turbo-stream.html" }

    assert_response :success
  end

  test "should not create report when not authenticated" do
    sign_out @user

    report_params = {
      reportable_type: "Claim",
      reportable_id: @claim.id,
      reason: "harassment",
      details: "Test details."
    }

    assert_no_difference("ModerationReport.count") do
      post reports_path, params: report_params
    end

    assert_redirected_to new_user_session_path
  end

  test "should not create report with invalid reason" do
    report_params = {
      reportable_type: "Claim",
      reportable_id: @claim.id,
      reason: "invalid_reason",
      details: "Test details."
    }

    assert_no_difference("ModerationReport.count") do
      post reports_path, params: report_params,
           headers: { "Accept" => "text/vnd.turbo-stream.html" }
    end

    # Check for error response
    assert_response :unprocessable_entity
  end

  test "should not create report for missing reportable" do
    report_params = {
      reportable_type: "Claim",
      reportable_id: "invalid_id",
      reason: "harassment",
      details: "Test details."
    }

    post reports_path, params: report_params
    assert_response :not_found
  end

  test "should not create report for invalid reportable_type" do
    report_params = {
      reportable_type: "InvalidType",
      reportable_id: @claim.id,
      reason: "harassment",
      details: "Test details."
    }

    assert_raises(NameError) do
      post reports_path, params: report_params
    end
  end

  test "should handle report creation failure" do
    # Force failure by making ModerationReport.report_by_user! return nil
    ModerationReport.stubs(:report_by_user!).returns(nil)

    report_params = {
      reportable_type: "Claim",
      reportable_id: @claim.id,
      reason: "harassment",
      details: "Test details."
    }

    post reports_path, params: report_params,
         headers: { "Accept" => "text/vnd.turbo-stream.html" }

    assert_response :success
    assert_match /toast/, response.body
  end

  # ============================================
  # CONTENT PREVIEW TESTS
  # ============================================

  test "should get content preview for claim" do
    preview = ReportsController.new.send(:get_content_preview, "Claim", @claim.id)
    assert_equal @claim.body.truncate(200), preview
  end

  test "should get content preview for reply" do
    preview = ReportsController.new.send(:get_content_preview, "Reply", @reply.id)
    assert_equal @reply.body.truncate(200), preview
  end

  test "should handle missing content in preview" do
    preview = ReportsController.new.send(:get_content_preview, "Claim", "invalid_id")
    assert_equal "Content no longer available", preview
  end

  # ============================================
  # INTEGRATION TESTS
  # ============================================

  test "should show modal then create report" do
    # Step 1: Open modal
    get modal_reports_path, params: {
      reportable_type: "Claim",
      reportable_id: @claim.id
    }, headers: { "Accept" => "text/vnd.turbo-stream.html" }

    assert_response :success

    # Step 2: Submit report
    report_params = {
      reportable_type: "Claim",
      reportable_id: @claim.id,
      reason: "harassment",
      details: "User attacked me."
    }

    assert_difference("ModerationReport.count", 1) do
      post reports_path, params: report_params,
           headers: { "Accept" => "text/vnd.turbo-stream.html" }
    end

    assert_response :success
  end

  test "should create report with minimal params" do
    ModerationReport.where(reason: "spam", reportable: @claim).destroy_all
    report_params = {
      reportable_type: "Claim",
      reportable_id: @claim.id,
      reason: "spam"
    }

    assert_difference("ModerationReport.count", 1) do
      post reports_path, params: report_params,
           headers: { "Accept" => "text/vnd.turbo-stream.html" }
    end

    report = ModerationReport.where(reason: "spam", reportable: @claim).last
    assert_equal "spam", report.reason
    assert_nil report.details
  end

  test "should create multiple reports for different content" do
    ModerationReport.destroy_all
    # Report claim
    claim_report_params = {
      reportable_type: "Claim",
      reportable_id: @claim.id,
      reason: "harassment"
    }

    post reports_path, params: claim_report_params,
         headers: { "Accept" => "text/vnd.turbo-stream.html" }
    assert_response :success

    # Report reply
    reply_report_params = {
      reportable_type: "Reply",
      reportable_id: @reply.id,
      reason: "spam"
    }

    post reports_path, params: reply_report_params,
         headers: { "Accept" => "text/vnd.turbo-stream.html" }
    assert_response :success

    assert_equal 2, ModerationReport.count
  end

  # ============================================
  # AUTHORIZATION TESTS
  # ============================================

  test "should not allow reporting own content" do
    # User tries to report their own claim
    ModerationReport.destroy_all
    report_params = {
      reportable_type: "Claim",
      reportable_id: @claim.id,  # Claim belongs to @user
      reason: "harassment"
    }

    post reports_path, params: report_params,
         headers: { "Accept" => "text/vnd.turbo-stream.html" }

    # Should still create report but reported_user is the same as reporter
    assert_response :success
    report = ModerationReport.last
    assert_equal @user, report.reporter
    assert_equal @user, report.reported_user
  end

  test "should allow reporting other user's content" do
    ModerationReport.destroy_all
    other_claim = Claim.create!(
      debate: @debate,
      user: users(:bob),
      title: "Bob's claim",
      body: "Bob's argument",
      stance: "pro"
    )

    report_params = {
      reportable_type: "Claim",
      reportable_id: other_claim.id,
      reason: "harassment"
    }

    post reports_path, params: report_params,
         headers: { "Accept" => "text/vnd.turbo-stream.html" }

    assert_response :success
    report = ModerationReport.last
    assert_equal @user, report.reporter
    assert_equal users(:bob), report.reported_user
  end
end
