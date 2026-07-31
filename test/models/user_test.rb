# test/models/user_test.rb

require "test_helper"

class UserTest < ActiveSupport::TestCase
  def setup
    @user = users(:alice)
  end

  test "should be valid" do
    assert @user.valid?
  end

  test "requires username" do
    @user.username = nil
    assert_not @user.valid?
  end

  test "requires email" do
    @user.email = nil
    assert_not @user.valid?
  end

  test "requires first_name" do
    @user.first_name = nil
    assert_not @user.valid?
  end

  test "username should be unique" do
    duplicate = User.new(
      username: @user.username,
      email: "unique@example.com",
      first_name: "Unique",
      password: "Password123!"
    )
    assert_not duplicate.valid?
  end

  test "email should be unique" do
    duplicate = User.new(
      username: "unique_user",
      email: @user.email,
      first_name: "Unique",
      password: "Password123!"
    )
    assert_not duplicate.valid?
  end

  test "has many claims" do
    assert_respond_to @user, :claims
  end

  test "has many replies" do
    assert_respond_to @user, :replies
  end

  test "has many debate_participants" do
    assert_respond_to @user, :debate_participants
  end

  test "has many debates through participants" do
    assert_respond_to @user, :debates
  end

  test "has many notifications" do
    assert_respond_to @user, :notifications
  end

  test "has many submitted_reports" do
    assert_respond_to @user, :submitted_reports
  end

  test "has many received_reports" do
    assert_respond_to @user, :received_reports
  end

  test "has one user_stat" do
    assert_respond_to @user, :user_stat
  end

  test "has many achievements" do
    assert_respond_to @user, :user_achievements
  end

  test "display_name returns full name" do
    assert_equal "Alice Wonder", @user.display_name
  end

  test "display_name returns first_name if last_name blank" do
    user = users(:bob)
    user.last_name = ""
    assert_equal user.first_name, user.display_name
  end

  test "participating_in? returns true if user participates" do
    debate = debates(:ai_debate)
    assert @user.participating_in?(debate)
  end

  test "participating_in? returns false if user not participating" do
    debate = debates(:mars_debate)
    assert_not @user.participating_in?(debate)
  end

  test "ai_user returns system user" do
    ai_user = users(:ai_user)
    assert_equal ai_user, User.ai_user
  end

  test "ai? returns true for system user" do
    ai_user = users(:ai_user)
    assert ai_user.ai?
  end

  test "human? returns true for non-system user" do
    assert @user.human?
  end

  test "saving alice with uppercase username should downcase it" do
    @user.username = "SAVE_ALICE"
    @user.save!
    assert_equal "save_alice", @user.username
  end

  test "updating alices username should trigger downcase with caps" do
    @user.update!(username: "UPDATE_ALICE")
    assert_equal "update_alice", @user.username
  end

  test "updating alices username should trigger downcase with titlecase" do
    @user.update!(username: "Update_Alice")
    assert_equal "update_alice", @user.username
  end

  test "updating alices username should trigger downcase with number" do
    @user.update!(username: "ALICE_123")
    assert_equal "alice_123", @user.username
  end

  test "updating alices username should trigger downcase with spl char" do
    @user.update!(username: "ALICE_123@$")
    assert_equal "alice_123@$", @user.username
  end

  test "updating alices username should trigger downcase with empty string" do
    @user.update(username: "")
    assert_not @user.valid?
  end
end
