# test/controllers/admin/moderation_reports_controller_test.rb

require "test_helper"

class Admin::ModerationReportsControllerTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers
  def setup
    sign_in users(:dave) # Admin user
    @report = moderation_reports(:pending_report)
  end

  test "should resolve report" do
    patch resolve_admin_moderation_report_path(@report), params: { resolution_notes: "Resolved" }
    assert_redirected_to admin_dashboard_tab_path(tab: "moderation")
    @report.reload
    assert_equal "resolved", @report.status
  end

  test "should warn user" do
    patch warn_user_admin_moderation_report_path(@report)
    assert_redirected_to admin_dashboard_tab_path(tab: "moderation")
    @report.reload
    assert_equal "resolved", @report.status
    assert_equal "warn_user", @report.action_taken
  end

  test "should ban user" do
    patch ban_user_admin_moderation_report_path(@report)
    assert_redirected_to admin_dashboard_tab_path(tab: "moderation")
    @report.reload
    assert_equal "resolved", @report.status
    assert_equal "ban_user", @report.action_taken
  end

  test "should suspend_user user" do
    patch suspend_user_admin_moderation_report_path(@report)
    assert_redirected_to admin_dashboard_tab_path(tab: "moderation")
    @report.reload
    assert_equal "resolved", @report.status
    assert_equal "suspend_user", @report.action_taken
  end
end
