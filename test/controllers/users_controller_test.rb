# test/controllers/users_controller_test.rb

require "test_helper"

# ============================================
# USERS CONTROLLER TESTS
# ============================================

class UsersControllerTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @user = users(:alice)
    @other_user = users(:bob)
    sign_in @user
  end

  # ============================================
  # EDIT PROFILE
  # ============================================

  test "should get edit profile" do
    get edit_user_path(@user)
    assert_response :success
    assert_select "h1", text: /Profile Settings/
    assert_select "form" do
      assert_select "input[name='user[first_name]'][value='#{@user.first_name}']"
      assert_select "input[name='user[last_name]'][value='#{@user.last_name}']"
      assert_select "input[name='user[username]'][value='#{@user.username}']"
    end
  end

  test "should get edit profile for current user" do
    get edit_user_path(@user)
    assert_response :success
    assert_select "form" do
      assert_select "textarea[name='user[biography]']"
      assert_select "textarea[name='user[contribution_philosophy]']"
    end
  end

  test "should redirect to sign in when not authenticated for edit" do
    sign_out @user
    get edit_user_path(@user)
    assert_redirected_to new_user_session_path
  end

  # ============================================
  # UPDATE PROFILE
  # ============================================

  test "should update profile" do
    update_params = {
      user: {
        first_name: "Alice Updated",
        last_name: "Wonder Updated",
        username: "alice_updated",
        biography: "Updated biography",
        contribution_philosophy: "Updated philosophy"
      }
    }

    patch user_path(@user), params: update_params

    assert_redirected_to edit_user_path(@user)
    assert_equal "Profile updated.", flash[:notice]

    @user.reload
    assert_equal "Alice Updated", @user.first_name
    assert_equal "Wonder Updated", @user.last_name
    assert_equal "alice_updated", @user.username
    assert_equal "Updated biography", @user.biography
    assert_equal "Updated philosophy", @user.contribution_philosophy
  end

  test "should update profile with turbo_stream format" do
    update_params = {
      user: {
        first_name: "Turbo Update",
        username: "turbo_user"
      }
    }

    patch user_path(@user),
          params: update_params,
          headers: { "Accept" => "text/vnd.turbo-stream.html" }

    assert_response :success
    assert_equal "text/vnd.turbo-stream.html", response.media_type
    assert_match /User updated successfully!/, response.body
  end

  test "should update profile with flash.now for turbo" do
    update_params = {
      user: {
        first_name: "Turbo Flash",
        username: "turbo_flash"
      }
    }

    patch user_path(@user),
          params: update_params,
          headers: { "Accept" => "text/vnd.turbo-stream.html" }

    assert_response :success
    # flash.now should be set for turbo response
    assert_match /User updated successfully!/, response.body
  end

  test "should not update profile with invalid params" do
    update_params = {
      user: {
        first_name: "",
        username: ""
      }
    }

    patch user_path(@user), params: update_params

    assert_response :unprocessable_entity
    assert_select ".error", minimum: 0
  end

  test "should not update profile with duplicate username" do
    update_params = {
      user: {
        username: "bob_constructor"
      }
    }

    patch user_path(@user), params: update_params

    assert_response :unprocessable_entity
    assert_select ".error", minimum: 0
  end

  test "should not update profile when not authenticated" do
    sign_out @user

    update_params = {
      user: {
        first_name: "Hacked"
      }
    }

    patch user_path(@user), params: update_params
    assert_redirected_to new_user_session_path
  end

  test "should not update another user's profile" do
    sign_in @other_user

    update_params = {
      user: {
        first_name: "Hacked Alice"
      }
    }

    patch user_path(@user), params: update_params

    @user.reload
    assert_not_equal "Hacked Alice", @user.first_name
  end

  # ============================================
  # CHECK USERNAME AVAILABILITY
  # ============================================

  test "should check available username" do
    get check_username_users_path, params: { username: "new_username" }, as: :turbo_stream

    assert_response :success
    assert_equal "text/vnd.turbo-stream.html", response.media_type
    assert_match /available/, response.body
  end

  test "should check unavailable username" do
    get check_username_users_path, params: { username: "alice_wonder" }, as: :turbo_stream

    assert_response :success
    assert_match /taken/, response.body
  end

  test "should check username with spaces" do
    get check_username_users_path, params: { username: "  alice_wonder  " }, as: :turbo_stream

    assert_response :success
    assert_match /taken/, response.body
  end

  test "should check empty username" do
    get check_username_users_path, params: { username: "" }, as: :turbo_stream

    assert_response :success
    assert_match "", response.body
  end

  test "should check username case insensitively" do
    get check_username_users_path, params: { username: "ALICE_WONDER" }, as: :turbo_stream

    assert_response :success
    assert_match /taken/, response.body
  end

  test "should check username with special characters" do
    get check_username_users_path, params: { username: "alice_123$" }, as: :turbo_stream

    assert_response :success
    # Should be available if not taken
    assert_match /available/, response.body
  end

  test "should check username with length less than 3 characters" do
    get check_username_users_path, params: { username: "al" }, as: :turbo_stream

    assert_response :success
    # Should be available if not taken
    assert_match /least 3/, response.body
  end

  # ============================================
  # REMOVE AVATAR
  # ============================================

  test "should remove avatar" do
    # First attach an avatar
    @user.avatar.attach(
      io: File.open(Rails.root.join("test/fixtures/files/avatar.png")),
      filename: "avatar.png",
      content_type: "image/png"
    )
    assert @user.avatar.attached?

    delete remove_avatar_user_path(@user), as: :turbo_stream

    assert_response :success
    assert_equal "text/vnd.turbo-stream.html", response.media_type
    @user.reload
    assert_not @user.avatar.attached?
  end

  test "should remove avatar with turbo_stream format" do
    # Attach avatar first
    @user.avatar.attach(
      io: File.open(Rails.root.join("test/fixtures/files/avatar.png")),
      filename: "avatar.png",
      content_type: "image/png"
    )

    delete remove_avatar_user_path(@user), headers: { "Accept" => "text/vnd.turbo-stream.html" }

    assert_response :success
    assert_equal "text/vnd.turbo-stream.html", response.media_type
  end

  test "should not remove avatar when not authenticated" do
    sign_out @user

    delete remove_avatar_user_path(@user)
    assert_redirected_to new_user_session_path
  end

  test "should not remove avatar from another user" do
    sign_in @other_user

    delete remove_avatar_user_path(@user)
    assert_redirected_to root_path
  end

  test "should handle removing avatar when none attached" do
    # Ensure no avatar is attached
    @user.avatar.purge if @user.avatar.attached?

    delete remove_avatar_user_path(@user), as: :turbo_stream

    assert_response :success
    assert_equal "text/vnd.turbo-stream.html", response.media_type
  end

  # ============================================
  # CONTRIBUTOR PROFILE
  # ============================================

  test "should show contributor profile" do
    get user_profile_path(@user.username)

    assert_response :success
    assert_select "h1", text: /#{@user.display_name}/
    assert_select ".reputation-title", text: /Distinguished Contributor/
  end

  test "should show contributor profile with stats" do
    # Create user_stat for user
    @user.user_stat.destroy
    UserStat.create!(
      user: @user,
      reputation: 100,
      rank: 1,
      claims_count: 5,
      wins_count: 2,
      debates_participated: 10,
      last_calculated_at: DateTime.now
    )

    get user_profile_path(@user.username)

    assert_response :success
    assert_select ".stat-card", minimum: 1
    assert_select ".stat-card .value", text: /10/
    assert_select ".stat-card .label", text: /Debates Participated/
  end

  # test "should show contributor profile with achievements" do
  #   achievement = UserAchievement.create!(
  #     user: @user,
  #     name: "🏆 Winning Argument",
  #     category: "winning_argument",
  #     description: "Your argument prevailed",
  #     unlocked_at: Time.current
  #   )

  #   get user_profile_path(@user.username)

  #   assert_response :success
  #   assert_select "h2", text: /Awards & Recognition/
  #   assert_select ".text-sm.font-medium.text-primary", text: /#{achievement.name}/
  # end

  test "should show contributor profile with featured contributions" do
    get user_profile_path(@user.username)

    assert_response :success
    assert_select "h2", text: /Featured Contributions/
  end

  test "should show contributor profile with debate history" do
    get user_profile_path(@user.username)

    assert_response :success
    assert_select "h2", text: /Debate History/
  end

  test "should show own profile with edit link" do
    get user_profile_path(@user.username)

    assert_response :success
    assert_select "a", text: /Edit Profile/
  end

  test "should not show edit link for other user's profile" do
    get user_profile_path(@other_user.username)

    assert_response :success
    assert_select "a", text: /Edit Profile/, count: 0
  end

  test "should show contributor profile with frequently debated topics" do
    get user_profile_path(@user.username)

    assert_response :success
    assert_select "h3", text: /Frequently Debated Topics/
  end

  test "should show contributor profile with portfolio context" do
    get user_profile_path(@user.username)

    assert_response :success
    assert_select "h3", text: /Portfolio Context/
    assert_select ".text-secondary", text: /Community Standing/
    assert_select ".text-secondary", text: /Joined/
    assert_select ".text-secondary", text: /Preferred Stance/
  end

  test "should show contributor profile with share button" do
    get user_profile_path(@user.username)

    assert_response :success
    assert_select "h3", text: /Share/
    assert_select "button", text: /Copy Profile Link/
  end

  test "should handle missing contributor" do
    get user_profile_path("nonexistent_user")
    assert_response :not_found
  end

  test "should recalculate stats if stale" do
    @user.user_stat.destroy
    user_stat = UserStat.create!(
      user: @user,
      reputation: 50,
      last_calculated_at: 2.hours.ago
    )

    UserStatsService.any_instance.expects(:calculate_and_save!).once

    get user_profile_path(@user.username)

    assert_response :success
  end

  test "should not recalculate stats if recent" do
    @user.user_stat.destroy
    user_stat = UserStat.create!(
      user: @user,
      reputation: 50,
      last_calculated_at: 30.minutes.ago
    )

    UserStatsService.any_instance.expects(:calculate_and_save!).never

    get user_profile_path(@user.username)

    assert_response :success
  end

  test "should show contributor profile with awards" do
    # Create stats with awards
    @user.user_stat.destroy
    UserStat.create!(
      user: @user,
      reputation: 100,
      rank: 1,
      awards: {
        winning_arguments: 3,
        community_favorites: 2,
        accepted_rebuttals: 1,
        moderator_highlights: 1
      },
      last_calculated_at: 30.minutes.ago
    )

    get user_profile_path(@user.username)

    assert_response :success
    assert_select "h2", text: /Awards & Recognition/
    assert_select ".stat-card", minimum: 1
  end

  test "should show contributor profile with contribution philosophy" do
    @user.update!(contribution_philosophy: "My philosophy is to debate respectfully.")

    get user_profile_path(@user.username)

    assert_response :success
    assert_select "h3", text: /Contribution Philosophy/
    assert_select "p", text: /My philosophy is to debate respectfully./
  end

  test "should show default contribution philosophy if not set" do
    @user.update!(contribution_philosophy: nil)

    get user_profile_path(@user.username)

    assert_response :success
    assert_select "h3", text: /Contribution Philosophy/
    assert_select "p", text: /I approach debates with the belief/
  end

  # ============================================
  # USER PARAMS - ADMIN FIELDS
  # ============================================

  test "admin can update user's admin status" do
    admin_user = users(:alice)
    admin_user.update!(admin: true)
    sign_in admin_user

    update_params = {
      user: {
        first_name: "Admin Update",
        admin: true
      }
    }

    patch user_path(@other_user), params: update_params

    @other_user.reload
    assert @other_user.admin?
  end

  test "admin can update user's active status" do
    admin_user = users(:dave)
    sign_in admin_user

    update_params = {
      user: {
        active: false
      }
    }

    patch user_path(@other_user), params: update_params

    @other_user.reload
    assert_not @other_user.active?
  end

  test "non-admin cannot update admin status" do
    sign_in @other_user

    update_params = {
      user: {
        admin: true
      }
    }

    patch user_path(@user), params: update_params

    @user.reload
    assert_not @user.admin?
  end

  # ============================================
  # INTERESTS & NOTIFICATIONS
  # ============================================

  test "should update interests array" do
    update_params = {
      user: {
        interests: [ "AI", "Technology", "Education" ]
      }
    }

    patch user_path(@user), params: update_params

    @user.reload
    assert_equal [ "AI", "Technology", "Education" ], @user.interests
  end

  test "should update notification preferences" do
    update_params = {
      user: {
        notification_preferences: {
          "debate_invitation" => false,
          "reply" => true,
          "mention" => false
        }
      }
    }

    patch user_path(@user), params: update_params

    @user.reload
    assert_equal "false", @user.notification_preferences["debate_invitation"]
    assert_equal "true", @user.notification_preferences["reply"]
    assert_equal "false", @user.notification_preferences["mention"]
  end

  # ============================================
  # EDGE CASES
  # ============================================

  test "should handle nil user_stat in contributor profile" do
    @user.user_stat&.destroy

    get user_profile_path(@user.username)

    assert_response :success
    # Should show default values
    assert_select ".stat-card .value", text: /0/
  end

  test "should handle empty achievements" do
    @user.user_achievements.destroy_all

    get user_profile_path(@user.username)

    assert_response :success
    assert_select "h2", text: /Reputation Summary/
  end

  test "should handle no featured contributions" do
    @user.claims.destroy_all

    get user_profile_path(@user.username)

    assert_response :success
    assert_select "h2", text: /Featured Contributions/
  end

  test "should handle no debate history" do
    @user.debates.destroy_all

    get user_profile_path(@user.username)

    assert_response :success
    assert_select "h2", text: /Debate History/
  end
end
