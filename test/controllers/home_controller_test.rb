# test/controllers/home_controller_test.rb

require "test_helper"

# ============================================
# GUEST TESTS
# ============================================

class HomeControllerGuestTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    sign_out
  end

  # ============================================
  # Page Rendering
  # ============================================

  test "should show guest home page" do
    get root_path
    assert_response :success

    # Hero section
    assert_select "h1", /Debate ideas/
    assert_select "h1 span", /Shape the future/
  end

  test "guest should see hero stats" do
    get root_path
    assert_response :success
    assert_select ".text-muted span", text: /\d+/, minimum: 3
  end

  # ============================================
  # Categories
  # ============================================

  test "guest should see categories" do
    get root_path
    assert_response :success

    # Check category pills exist
    assert_select ".filter-chip", minimum: 1

    # Check category labels are visible
    categories = Category.all
    categories.each do |category|
      assert_select ".filter-chip", text: /#{category.name}/
    end
  end

  test "guest should see category grid" do
    get root_path
    assert_response :success
    assert_select ".grid .bg-surface\\/60", minimum: 1

    # Check category icons and names
    Category.all.each do |category|
      assert_select ".text-sm.font-medium.text-primary", text: /#{category.name}/
    end
  end

  test "guest should see Explore by category section" do
    get root_path
    assert_response :success
    assert_select "span", text: /Explore by category/
  end

  # ============================================
  # Featured Debates
  # ============================================

  test "guest should see featured debates" do
    get root_path
    assert_response :success

    # Check debate cards
    assert_select ".card", minimum: 1

    # Check for debate titles
    Debate.limit(6).each do |debate|
      assert_select ".card h3", text: /#{debate.title}/
    end
  end

  test "guest should see debate badges" do
    get root_path
    assert_response :success
    assert_select ".badge-category", minimum: 1
    assert_select ".badge-phase", minimum: 1
  end

  test "guest should see debate stats" do
    get root_path
    assert_response :success
    assert_select ".text-xs.text-muted", minimum: 1
  end

  # ============================================
  # Navigation & Authentication
  # ============================================

  test "guest should see navigation bar" do
    get root_path
    assert_response :success
    assert_select "nav", minimum: 1
  end

  test "guest should see login and signup buttons" do
    get root_path
    assert_response :success
    assert_select "a", text: /Log In/
    assert_select "a", text: /Sign Up/
  end

  test "guest should see browse debates link" do
    get root_path
    assert_response :success
    assert_select "a", text: /Browse/, minimum: 1
  end

  test "guest should see about link" do
    get root_path
    assert_response :success
    assert_select "a", text: /About/
  end

  # ============================================
  # CTA Section
  # ============================================

  test "guest should see CTA section" do
    get root_path
    assert_response :success
    assert_select "a", text: /Sign up free/
    assert_select "a", text: /Learn more/
  end

  test "guest should see CTA heading" do
    get root_path
    assert_response :success
    assert_select "h2", text: /Ready to join the debate/
  end

  # ============================================
  # Footer
  # ============================================

  test "guest should see footer" do
    get root_path
    assert_response :success
    assert_select "footer", minimum: 1
    assert_select "footer a", text: /Guidelines/
    assert_select "footer a", text: /Privacy/
    assert_select "footer a", text: /Terms/
  end

  # ============================================
  # Authenticated Content (Should Not Be Visible)
  # ============================================

  test "guest should not see Your Impact section" do
    get root_path
    assert_response :success
    assert_select "h2", text: /Your Impact/, count: 0
  end

  test "guest should not see Continue Your Debates" do
    get root_path
    assert_response :success
    assert_select "h2", text: /Continue Your Debates/, count: 0
  end

  test "guest should not see Recent Activity" do
    get root_path
    assert_response :success
    assert_select "h2", text: /Recent Activity/, count: 0
  end

  test "guest should not see Community Activity" do
    get root_path
    assert_response :success
    assert_select "h2", text: /Community Activity/, count: 0
  end

  test "guest should not see Trending Topics" do
    get root_path
    assert_response :success
    assert_select "h2", text: /Trending Topics/, count: 0
  end

  test "guest should not see Upcoming Debates" do
    get root_path
    assert_response :success
    assert_select "h2", text: /Upcoming Debates/, count: 0
  end

  test "guest should not see stats" do
    get root_path
    assert_response :success
    assert_select ".stat", count: 0
  end

  test "guest should not see user avatar" do
    get root_path
    assert_response :success
    assert_select ".avatar", count: 0
  end

  test "guest should not see logout button" do
    get root_path
    assert_response :success
    assert_select "button", text: /Logout/, count: 0
  end

  private
  def sign_out
    delete destroy_user_session_path
    follow_redirect!
  end
end


# ============================================
# AUTHENTICATED USER TESTS
# ============================================

class HomeControllerAuthenticatedTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @user = users(:alice)
    sign_in @user
  end

  # ============================================
  # Page Rendering
  # ============================================

  test "authenticated should show home page" do
    get root_path
    assert_response :success
    assert_select "h1", /Welcome back, Alice!/
  end

  test "authenticated should see user avatar" do
    get root_path
    assert_response :success
    assert_select ".avatar", minimum: 1
  end

  test "authenticated should see logout button" do
    get root_path
    assert_response :success
    assert_select "button", text: /Logout/
  end

  test "authenticated should not see login/signup buttons" do
    get root_path
    assert_response :success
    assert_select "a", text: /Log In/, count: 0
    assert_select "a", text: /Sign Up/, count: 0
  end

  # ============================================
  # Your Impact Section
  # ============================================

  test "authenticated should see Your Impact section" do
    get root_path
    assert_response :success
    assert_select "h2", text: /Your Impact/
  end

  test "authenticated should see stats cards" do
    get root_path
    assert_response :success
    assert_select ".stat", minimum: 1
    assert_select ".stat .value", minimum: 1
    assert_select ".stat .label", minimum: 1
  end

  test "authenticated should see reputation stat" do
    get root_path
    assert_response :success
    assert_select ".stat .label", text: /Reputation/
  end

  test "authenticated should see rank stat" do
    get root_path
    assert_response :success
    assert_select ".stat .label", text: /Rank/
  end

  test "authenticated should see claims stat" do
    get root_path
    assert_response :success
    assert_select ".stat .label", text: /Claims/
  end

  # ============================================
  # Continue Your Debates
  # ============================================

  test "authenticated should see Continue Your Debates section" do
    get root_path
    assert_response :success
    assert_select "h2", text: /Continue Your Debates/
  end

  test "authenticated should see pending notifications or empty state" do
    get root_path
    assert_response :success

    pending_count = Notification.where(user: @user).unread.pending_actions.count
    if pending_count > 0
      assert_select ".debate-item", minimum: 1
      assert_select ".badge-phase", minimum: 1
    else
      assert_select ".empty-state", text: /You're all caught up/
    end
  end

  test "authenticated should see action buttons for pending items" do
    get root_path
    assert_response :success

    if Notification.where(user: @user).unread.pending_actions.any?
      assert_select ".action .btn", minimum: 1
    end
  end

  # ============================================
  # Recent Activity
  # ============================================

  test "authenticated should see Recent Activity section" do
    get root_path
    assert_response :success
    assert_select "h2", text: /Recent Activity/
  end

  test "authenticated should see activity items or empty state" do
    get root_path
    assert_response :success

    activities = UserActivity.for_user(@user).recent.limit(5)
    if activities.any?
      assert_select ".activity-item", minimum: 1
      assert_select ".activity-item .desc", minimum: 1
      assert_select ".activity-item .time", minimum: 1
    else
      assert_select ".empty-state", text: /Your recent participation/
    end
  end

  test "authenticated should see activity icons" do
    get root_path
    assert_response :success

    if UserActivity.for_user(@user).recent.any?
      assert_select ".activity-item .icon", minimum: 1
    end
  end

  # ============================================
  # Community Activity
  # ============================================

  test "authenticated should see Community Activity section" do
    get root_path
    assert_response :success
    assert_select "h2", text: /Community Activity/
  end

  test "authenticated should see community feed items" do
    get root_path
    assert_response :success

    if DebateTransition.recent.any?
      assert_select ".feed-item", minimum: 1
    end
  end

  test "authenticated should see community feed icons" do
    get root_path
    assert_response :success

    if DebateTransition.recent.any?
      assert_select ".feed-item .icon", minimum: 1
    end
  end

  # ============================================
  # Trending Topics
  # ============================================

  test "authenticated should see Trending Topics section" do
    get root_path
    assert_response :success
    assert_select "h2", text: /Trending Topics/
  end

  test "authenticated should see trending tags" do
    get root_path
    assert_response :success

    tags = Debate.pluck(:tags).flatten.uniq
    if tags.any?
      assert_select ".interest-chip", minimum: 1
    end
  end

  # ============================================
  # Upcoming Debates
  # ============================================

  test "authenticated should see Upcoming Debates section" do
    get root_path
    assert_response :success
    assert_select "h2", text: /Upcoming Debates/
  end

  test "authenticated should see upcoming debate items or empty state" do
    get root_path
    assert_response :success

    upcoming = Debate.where(phase: "upcoming").where("starts_at > ?", Time.current).limit(5)
    if upcoming.any?
      assert_select ".upcoming-item", minimum: 1
      assert_select ".upcoming-item .debate-link", minimum: 1
      assert_select ".upcoming-item .meta", minimum: 1
    else
      assert_select ".empty-state", text: /No upcoming debates/
    end
  end

  # ============================================
  # Activity Grouping
  # ============================================

  test "authenticated should see activity grouped by date" do
    get root_path
    assert_response :success

    if UserActivity.for_user(@user).recent.any?
      date_labels = [ "Today", "Yesterday", "Last Week" ]
      found = false
      date_labels.each do |label|
        if response.body.include?(label)
          found = true
          break
        end
      end
      # At least one date group should exist if activities exist
      assert found, "No date group headers found in activities"
    else
      assert true
    end
  end

  # ============================================
  # Navigation
  # ============================================

  test "authenticated should see navigation bar" do
    get root_path
    assert_response :success
    assert_select "nav", minimum: 1
  end

  test "authenticated should see browse debates link" do
    get root_path
    assert_response :success
    assert_select "a", text: /Browse/, minimum: 1
  end

  test "authenticated should see about link" do
    get root_path
    assert_response :success
    assert_select "a", text: /About/
  end

  # ============================================
  # Footer
  # ============================================

  test "authenticated should see footer" do
    get root_path
    assert_response :success
    assert_select "footer", minimum: 1
    assert_select "footer a", text: /Guidelines/
    assert_select "footer a", text: /Privacy/
    assert_select "footer a", text: /Terms/
  end

  # ============================================
  # Edge Cases
  # ============================================

  test "authenticated with no notifications should show empty state" do
    Notification.where(user: @user).destroy_all

    get root_path
    assert_response :success
    assert_select ".empty-state", text: /You're all caught up/
  end

  test "authenticated with no activities should show empty state" do
    UserActivity.where(user: @user).destroy_all

    get root_path
    assert_response :success
    assert_select ".empty-state", text: /Your recent participation/
  end

  test "authenticated with no upcoming debates should show empty state" do
    Debate.where(phase: "upcoming").destroy_all

    get root_path
    assert_response :success
    assert_select ".empty-state", text: /No upcoming debates/
  end

  test "authenticated with user stats should show numbers" do
    get root_path
    assert_response :success

    if @user.user_stat.present?
      assert_select ".stat .value", text: /\d+/
    end
  end

  test "authenticated without user stats should show zeros or nil" do
    @user.user_stat&.destroy
    @user.reload

    get root_path
    assert_response :success
    # Stats section should still render
    assert_select "h2", text: /Your Impact/
  end

  # ============================================
  # CTA Should Not Be Visible
  # ============================================

  test "authenticated should not see CTA section" do
    get root_path
    assert_response :success
    assert_select "a", text: /Sign up free/, count: 0
    assert_select "a", text: /Learn more/, count: 0
    assert_select "h2", text: /Ready to join the debate/, count: 0
  end
end
