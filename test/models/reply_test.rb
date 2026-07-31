# test/models/reply_test.rb

require "test_helper"

class ReplyTest < ActiveSupport::TestCase
  def setup
    @reply = replies(:reply_ai_agree)
  end

  test "should be valid" do
    assert @reply.valid?
  end

  test "requires body" do
    @reply.body = nil
    assert_not @reply.valid?
  end

  test "belongs to claim" do
    assert_respond_to @reply, :claim
  end

  test "belongs to user" do
    assert_respond_to @reply, :user
  end

  test "belongs to parent (optional)" do
    assert_respond_to @reply, :parent
  end

  test "has many replies" do
    assert_respond_to @reply, :replies
  end

  test "delegate debate to claim" do
    assert_equal @reply.claim.debate, @reply.debate
  end

  test "delegate title to claim" do
    assert_equal @reply.claim.title, @reply.claim_title
  end

  test "total_votes returns vote_value" do
    reply = replies(:reply_ai_agree)
    assert_equal 0, reply.total_votes
  end

  test "root? returns true if no parent" do
    assert @reply.root?
  end

  test "root? returns false if has parent" do
    reply = Reply.new(parent: replies(:reply_ai_agree))
    assert_not reply.root?
  end

  test "reply? returns true if has parent" do
    reply = Reply.new(parent: replies(:reply_ai_agree))
    assert reply.reply?
  end

  test "reply? returns false if no parent" do
    assert_not @reply.reply?
  end

  test "nested_replies returns replies with parent" do
    reply = replies(:reply_ai_agree)
    assert_kind_of ActiveRecord::Relation, reply.nested_replies
  end

  test "stance_badge_class returns pro class" do
    reply = replies(:reply_ai_agree)
    assert_includes reply.stance_badge_class, "green"
  end

  test "stance_badge_class returns con class" do
    reply = replies(:reply_ai_disagree)
    assert_includes reply.stance_badge_class, "red"
  end

  test "stance_badge_class returns empty for no stance" do
    reply = Reply.new(body: "Test", stance: nil)
    assert_equal "", reply.stance_badge_class
  end

  test "stance_label returns capitalized stance" do
    assert_equal "Pro", replies(:reply_ai_agree).stance_label
    assert_equal "Con", replies(:reply_ai_disagree).stance_label
  end
end
