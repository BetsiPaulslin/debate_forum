# test/models/user_achievement_test.rb

require "test_helper"

class UserAchievementTest < ActiveSupport::TestCase
  def setup
    @achievement = user_achievements(:alice_winning_argument)
  end

  test "should be valid" do
    assert @achievement.valid?
  end

  test "requires user" do
    @achievement.user = nil
    assert_not @achievement.valid?
  end

  test "requires name" do
    @achievement.name = nil
    assert_not @achievement.valid?
  end

  test "requires category" do
    @achievement.category = nil
    assert_not @achievement.valid?
  end

  test "requires unlocked_at" do
    @achievement.unlocked_at = nil
    assert_not @achievement.valid?
  end

  test "belongs to user" do
    assert_respond_to @achievement, :user
  end

  test "by_category scope filters by category" do
    achievements = UserAchievement.by_category("winning_argument")
    achievements.each do |a|
      assert_equal "winning_argument", a.category
    end
  end

  test "recent scope orders by unlocked_at desc" do
    achievements = UserAchievement.recent
    assert achievements.first.unlocked_at >= achievements.last.unlocked_at
  end

  test "unlock! creates achievement" do
    user = users(:bob)
    assert_difference "UserAchievement.count", 1 do
      UserAchievement.unlock!(user, "winning_argument", { debate_count: 1 })
    end
  end

  test "unlock! doesn't duplicate achievement" do
    user = users(:alice)
    assert_no_difference "UserAchievement.count" do
      UserAchievement.unlock!(user, "winning_argument", { debate_count: 2 })
    end
  end

  test "achievement_name returns correct name" do
    assert_equal "🏆 Winning Argument", UserAchievement.achievement_name("winning_argument")
    assert_equal "★ Community Favorite", UserAchievement.achievement_name("community_favorite")
    assert_equal "✓ Accepted Rebuttal", UserAchievement.achievement_name("accepted_rebuttal")
  end

  test "achievement_description returns correct description" do
    assert_equal "Your argument prevailed in a debate", UserAchievement.achievement_description("winning_argument")
    assert_equal "Your argument was rated top by the community", UserAchievement.achievement_description("community_favorite")
  end
end
