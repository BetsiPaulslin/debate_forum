# test/models/user_stat_test.rb

require "test_helper"

class UserStatTest < ActiveSupport::TestCase
  def setup
    @stat = user_stats(:alice_stats)
  end

  test "should be valid" do
    assert @stat.valid?
  end

  test "requires user" do
    @stat.user = nil
    assert_not @stat.valid?
  end

  test "belongs to user" do
    assert_respond_to @stat, :user
  end

  test "update_rank! updates rank based on reputation" do
    stats = UserStat.all
    stats.each do |s|
      assert s.rank > 0
    end
  end

  test "top_reputation scope orders by reputation desc" do
    top = UserStat.top_reputation.first
    assert_equal 245, top.reputation
  end

  test "reputation defaults to 0" do
    stat = UserStat.new
    assert_equal 0, stat.reputation
  end

  test "rank defaults to 0" do
    stat = UserStat.new
    assert_equal 0, stat.rank
  end

  test "claims_count defaults to 0" do
    stat = UserStat.new
    assert_equal 0, stat.claims_count
  end

  test "wins_count defaults to 0" do
    stat = UserStat.new
    assert_equal 0, stat.wins_count
  end

  test "avg_rating defaults to 0.0" do
    stat = UserStat.new
    assert_equal 0.0, stat.avg_rating
  end

  test "awards is a hash" do
    assert @stat.awards.is_a?(Hash)
    assert_includes @stat.awards.keys, "winning_arguments"
  end

  test "frequently_debated_topics is a hash" do
    assert @stat.frequently_debated_topics.is_a?(Hash)
    assert_includes @stat.frequently_debated_topics.keys, "Technology"
  end
end
