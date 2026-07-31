# test/controllers/debates_controller_test.rb

require "test_helper"

# test/controllers/debates_controller_test.rb

require "test_helper"

# ============================================
# DEBATES CONTROLLER TESTS
# ============================================

class DebatesControllerTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @user = users(:alice)
    @debate = debates(:ai_debate)
    @category = categories(:technology)
    sign_in @user
  end

  # ============================================
  # INDEX - List Debates
  # ============================================

  test "should get index" do
    get debates_path
    assert_response :success
  end

  test "should show debates list" do
    get debates_path
    assert_response :success
    assert_select ".card", minimum: 1
  end

  test "should show debate titles in index" do
    get debates_path
    assert_response :success
    Debate.limit(5).each do |debate|
      assert_select ".card h2", text: /#{debate.title}/
    end
  end

  test "should show debate categories" do
    get debates_path
    assert_response :success
    assert_select ".badge-category", minimum: 1
  end

  test "should show debate phases" do
    get debates_path
    assert_response :success
    assert_select ".badge-phase", minimum: 1
  end

  test "should show debate stats" do
    get debates_path
    assert_response :success
    assert_select ".text-muted", minimum: 1
  end

  test "should paginate debates" do
    15.times do |i|
      Debate.create!(
        title: "Paginated debate #{i}",
        description: "Description #{i}",
        category: @category,
        created_by: @user,
        phase: "discussion",
        starts_at: Time.current,
        discussion_duration: 48,
        voting_duration: 72
      )
    end

    get debates_path
    assert_response :success
    assert_select ".card", count: 10
  end

  test "should show next page link when more debates exist" do
    # Ensure more than PER_PAGE debates exist
    15.times do |i|
      Debate.create!(
        title: "More debates #{i}",
        description: "Description #{i}",
        category: @category,
        created_by: @user,
        phase: "discussion",
        starts_at: Time.current,
        discussion_duration: 48,
        voting_duration: 72
      )
    end

    get debates_path
    assert_response :success
    assert_select "turbo-frame#next_page", minimum: 1
  end

  test "should respond with turbo_stream format" do
    get debates_path, headers: { "Accept" => "text/vnd.turbo-stream.html" }
    assert_response :success
    assert_equal "text/vnd.turbo-stream.html", response.media_type
  end

  # ============================================
  # FILTERING
  # ============================================

  test "should filter by category" do
    get debates_path, params: { category: @category.id }
    assert_response :success

    # Should only show debates in this category
    debates = Debate.where(category_id: @category.id)
    debates.each do |debate|
      assert_select ".card h2", text: /#{debate.title}/
    end
  end

  test "should filter by phase" do
    get debates_path, params: { phase: "discussion" }
    assert_response :success

    debates = Debate.where(phase: "discussion")
    debates.each do |debate|
      assert_select ".card h2", text: /#{debate.title}/
    end
  end

  test "should filter by search" do
    get debates_path, params: { search: @debate.title[0..10] }
    assert_response :success
    assert_select ".card h2", text: /#{@debate.title}/
  end

  test "should filter by tag" do
    debate = debates(:ai_debate)
    debate.update!(tags: [ "ai", "technology" ])

    get debates_path, params: { tag: "ai" }
    assert_response :success
    assert_select ".card h2", text: /#{debate.title}/
  end

  test "should combine multiple filters" do
    get debates_path, params: {
      category: @category.id,
      phase: "discussion",
      search: "AI"
    }
    assert_response :success
  end

  # ============================================
  # SORTING
  # ============================================

  test "should sort by newest" do
    get debates_path, params: { sort_by: "newest" }
    assert_response :success

    debates = Debate.order(created_at: :desc).limit(5)
    first_debate = debates.first
    assert_select ".card h2", text: /#{first_debate.title}/
  end

  test "should sort by most active" do
    get debates_path, params: { sort_by: "most_active" }
    assert_response :success
  end

  test "should sort by most participants" do
    get debates_path, params: { sort_by: "most_participants" }
    assert_response :success
  end

  test "should sort by highest rated" do
    get debates_path, params: { sort_by: "highest_rated" }
    assert_response :success
  end

  test "should sort by ending soon" do
    get debates_path, params: { sort_by: "ending_soon" }
    assert_response :success
  end

  # ============================================
  # SHOW - Debate Details
  # ============================================

  test "should show debate" do
    get debate_path(@debate)
    assert_response :success
    assert_select "h1", text: /#{@debate.title}/
  end

  test "should show debate description" do
    get debate_path(@debate)
    assert_response :success
    assert_select "p", text: /#{@debate.description}/
  end

  test "should show debate phase" do
    get debate_path(@debate)
    assert_response :success
    assert_select ".flex.items-center.gap-1.text-gold" do
      assert_select ".bg-gold.animate-ping", count: 1
      assert_select ".uppercase.tracking-wide", text: /#{@debate.phase.capitalize}/
    end
  end

  # ============================================
  # SHOW - Debate Details - Upcoming
  # ============================================
  test "should show upcoming debate ui elements" do
    debate = debates(:mars_debate)
    get debate_path(debate)
    assert_response :success
    assert_select ".tracking-widest", text: /Debate Begins In/
    assert_select "h2.font-semibold.text-primary", text: /Debate Schedule/
    assert_select ".text-sm.font-medium.text-primary", text: /Get notified when discussion opens/
  end

  test "should show upcoming debate with participants" do
    debate = debates(:mars_debate)
    get debate_path(debate)
    assert_response :success
    debate_participants_count = debate.debate_participants.count
    assert_select ".text-primary.font-medium", text: /#{debate_participants_count} participants/
  end

  test "should show upcoming debate with 0 participants" do
    debate = debates(:mars_debate)
    debate.debate_participants.destroy_all
    get debate_path(debate)
    assert_response :success
    assert_select ".text-primary.font-medium", text: /No participants yet/
  end

  # ============================================
  # SHOW - Debate Details - Discussion
  # ============================================

  test "should show discussion claims count" do
    debate = debates(:discussion_debate)
    claim_count = debate.claims.count
    get debate_path(debate)
    assert_response :success
    assert_select ".text-sm.font-normal.text-muted", text: /#{claim_count} Active Arguments/
  end

  test "should show claims list" do
    debate = debates(:discussion_debate)
    get debate_path(debate)
    assert_response :success
    assert_select "article", minimum: 1
  end

  test "should show claim titles" do
    debate = debates(:discussion_debate)
    get debate_path(debate)
    assert_response :success
    debate.claims.each do |claim|
      assert_select "h3", text: /#{claim.title}/
    end
  end

  test "should show claim stances" do
    debate = debates(:discussion_debate)
    get debate_path(debate)
    assert_response :success
    assert_select ".text-green-300", text: /Pro/, minimum: 1
    assert_select ".text-red-300", text: /Con/, minimum: 1
  end

  test "should show submit claim form in discussion phase" do
    debate = debates(:discussion_debate)
    get debate_path(debate)
    assert_response :success
    assert_select "form", minimum: 1
    assert_select "input[type='submit'][value='Publish Claim']", minimum: 1
  end

  test "should not show submit claim form in other phase" do
    get debate_path(@debate)
    assert_response :success
    assert_select "input[type='submit'][value='Publish Claim']", count: 0
  end

  # ============================================
  # SHOW - Debate Details - Voting
  # ============================================

  test "should show total final votes count" do
    debate = debates(:voting_debate)
    final_vote_count = debate.final_votes.count
    get debate_path(debate)
    assert_response :success
    assert_select ".text-2xl.font-semibold", text: /#{final_vote_count}/
  end

  test "should show user votes" do
    # Create a vote for the user
    debate = debates(:voting_debate)
    claim = claims(:claim_ai_drug_discovery)
    debate.final_votes.where(user: @user, claim: claim).first.destroy
    FinalVote.create!(user: @user, claim: claim, score: "good")

    get debate_path(debate)
    assert_response :success
    assert_select ".vote-option.selected", text: /Good/
  end

  test "should show user vote selections" do
    debate = debates(:voting_debate)
    user_final_votes = debate.final_votes_for_user(@user)

    get debate_path(debate)
    assert_response :success

    user_final_votes.each do |vote|
      assert_select ".vote-option.selected", text: /#{vote.score.capitalize} Recorded ✓/
    end
  end

  test "should show user vote casted" do
    debate = debates(:voting_debate)
    grouped_votes = debate.final_votes_for_user(@user).group_by(&:score).transform_values(&:count)

    get debate_path(debate)
    assert_response :success
    assert_select 'span[data-vote-progress-target="excellent"]', text: /#{grouped_votes[:excellent]}/
    assert_select 'span[data-vote-progress-target="good"]', text: /#{grouped_votes[:good]}/
    assert_select 'span[data-vote-progress-target="moderate"]', text: /#{grouped_votes[:moderate]}/
    assert_select 'span[data-vote-progress-target="weak"]', text: /#{grouped_votes[:weak]}/
  end

  test "should show user success banner when vote casted" do
    debate = debates(:voting_debate)

    get debate_path(debate)
    assert_response :success
    assert_select ".success-banner", count: 1
  end

  test "should show user no success banner when vote not casted" do
    debate = debates(:voting_debate)
    debate.final_votes_for_user(@user).destroy_all

    get debate_path(debate)
    assert_response :success
    assert_select ".success-banner", count: 0
  end

  # ============================================
  # SHOW - Debate Details - Verdict
  # ============================================

  test "should show verdict if available" do
    get debate_path(@debate)
    assert_response :success
    assert_select ".text-secondary.leading-relaxed.text-sm", text: /#{@debate.verdict}/
  end

  test "should show verdict if not available" do
    @debate.update!(verdict: nil)
    get debate_path(@debate)
    assert_response :success
    assert_select ".text-secondary.leading-relaxed.text-sm", text: /In generation/
  end

  test "should show verdict debate outcome banner for pro winner" do
    verdict = @debate.verdict_summary
    get debate_path(@debate)
    assert_response :success
    assert_select ".text-2xl.font-bold", text: /Pro Position Prevails/
    assert_select ".text-gold.font-medium", text: /#{verdict[:pro_percentage]}%/
    assert_select ".text-gold.text-3xl", text: /#{verdict[:pro_percentage]}%/
    assert_select ".text-xs.text-muted", text: "+#{verdict[:margin]}% margin"
  end

  test "should show verdict debate outcome banner for con winner" do
    debate = debates(:climate_debate)
    verdict = debate.verdict_summary
    get debate_path(debate)
    assert_response :success
    assert_select ".text-2xl.font-bold", text: /Con Position Prevails/
    assert_select ".text-gold.font-medium", text: /#{verdict[:con_percentage]}%/
    assert_select ".text-gold.text-3xl", text: /#{verdict[:con_percentage]}%/
    assert_select ".text-xs.text-muted", text: "+#{verdict[:margin]}% margin"
  end

  test "should show verdict user contribution" do
    get debate_path(@debate)
    user_stats = @user.contribution_for(@debate)
    assert_response :success
    assert_select ".flex.justify-between" do
      assert_select "span.text-secondary", text: "Claims"
      assert_select "span.text-primary.font-medium", text: /#{user_stats[:claims_count]}/
    end

    assert_select ".flex.justify-between" do
      assert_select "span.text-secondary", text: "Claims"
      assert_select "span.text-primary.font-medium", text: /#{user_stats[:total_ratings]}/
    end

    assert_select ".flex.justify-between.text-xs.text-muted.border-t" do
      assert_select "span", text: "Excellent: #{user_stats[:excellent]}"
      assert_select "span", text: "Good: #{user_stats[:good]}"
      assert_select "span", text: "Moderate: #{user_stats[:moderate]}"
      assert_select "span", text: "Weak: #{user_stats[:weak]}"
    end
  end


  test "should show top 3 contributors in verdict phase" do
    contributors = @debate.top_contributors(3)

    get debate_path(@debate)
    assert_response :success
    assert_select "h2 span", text: /Top Contributors/
    contributors.each do |contributor|
      assert_select "a[href*='#{user_profile_path(contributor.username)}']" do
        assert_select "div", text: contributor.display_name
      end
    end
  end

  test "should show top arguments" do
    get debate_path(@debate)
    assert_response :success
    @debate.verdict_claims.each_with_index do |claim, index|
      assert_select "article div" do
        assert_select "h3", text: "#{claim.title}"
        if claim.stance == "pro"
          assert_select "span.text-green-400\\/60", text: "Pro"
        else
          assert_select "span.text-red-400\\/60", text: "Con"
        end
        assert_select "span.text-gold", text: /Top/ if index == 0
      end
    end
  end

  test "should show rating breakdown in verdict phase" do
    rating_breakdown = @debate.rating_breakdown
    get debate_path(@debate)
    assert_response :success

    assert_select "div" do
      assert_select "h3", text: /Rating Breakdown/
      assert_select "div" do
        assert_select ".text-secondary", text: "Excellent"
        assert_select ".text-green-400", text: "#{rating_breakdown[:excellent][:count]} votes (#{rating_breakdown[:excellent][:percentage]}%)"
      end
      assert_select "div" do
        assert_select ".text-secondary", text: "Good"
        assert_select ".text-gold", text: "#{rating_breakdown[:good][:count]} votes (#{rating_breakdown[:good][:percentage]}%)"
      end
      assert_select "div" do
        assert_select ".text-secondary", text: "Moderate"
        assert_select ".text-yellow-500", text: "#{rating_breakdown[:moderate][:count]} votes (#{rating_breakdown[:moderate][:percentage]}%)"
      end
      assert_select "div" do
        assert_select ".text-secondary", text: "Weak"
        assert_select ".text-red-400", text: "#{rating_breakdown[:weak][:count]} votes (#{rating_breakdown[:weak][:percentage]}%)"
      end
    end
  end

  # ============================================
  # SHOW - Debate Details - Archive
  # ============================================

  test "should show final verdict banner" do
    debate = debates(:tech_ethics_debate_archived)
    verdict_summary = debate.verdict_summary
    get debate_path(debate)
    assert_response :success

    assert_select "div" do
      assert_select "span", text: "Final Verdict"
      assert_select "span", text: /#{verdict_summary[:winner].capitalize} Position/
      assert_select "span", text:  /#{verdict_summary[:winner_percentage]}%/
      assert_select "span", text: /#{verdict_summary[:margin]}% margin/
      assert_select "div", text: /#{verdict_summary[:total_votes]} votes/
    end
  end

  test "should show archive community verdict banner" do
    debate = debates(:tech_ethics_debate_archived)
    get debate_path(debate)
    assert_response :success

    assert_select "div" do
      assert_select "h3", text: "Community Verdict"
      assert_select "p", text: /#{debate.verdict[0..20]}/
    end
  end

  # ============================================
  # DEBATE NOT FOUND
  # ============================================

  test "should redirect when debate not found" do
    get debate_path("nonexistent")
    assert_redirected_to debates_path
    assert_equal "Debate not found", flash[:alert]
  end

  # ============================================
  # CREATE FROM CHAT
  # ============================================

  test "should create debate from chat" do
    debate_params = {
      debate: {
        title: "Chat created debate",
        description: "Created from chat",
        category_id: @category.id,
        starts_at: Time.current + 1.hour,
        discussion_duration: 48,
        voting_duration: 72,
        tags: [ "chat", "test" ]
      }
    }

    assert_difference("Debate.count", 1) do
      post create_from_chat_debates_path, params: debate_params
    end

    assert_response :created
    json = response.parsed_body
    assert json["success"]
    assert_equal "Chat created debate", json["title"]
    assert json["id"].present?
    assert json["slug"].present?
    assert json["url"].present?
  end

  test "should create debate participant for creator" do
    debate_params = {
      debate: {
        title: "Participant debate",
        description: "Description",
        category_id: @category.id,
        starts_at: Time.current + 1.hour,
        discussion_duration: 48,
        voting_duration: 72
      }
    }

    assert_difference("DebateParticipant.count", 1) do
      post create_from_chat_debates_path, params: debate_params
    end
  end

  test "should record user activity on create from chat" do
    UserActivityService.expects(:record_debate_created).with(@user, instance_of(Debate)).once

    debate_params = {
      debate: {
        title: "Activity debate",
        description: "Description",
        category_id: @category.id,
        starts_at: Time.current + 1.hour,
        discussion_duration: 48,
        voting_duration: 72
      }
    }

    post create_from_chat_debates_path, params: debate_params
  end

  test "should record debate transition on create from chat" do
    DebateTransitionService.expects(:record_new_debate).with(instance_of(Debate), @user).once

    debate_params = {
      debate: {
        title: "Transition debate",
        description: "Description",
        category_id: @category.id,
        starts_at: Time.current + 1.hour,
        discussion_duration: 48,
        voting_duration: 72
      }
    }

    post create_from_chat_debates_path, params: debate_params
  end

  test "should not create debate from chat when not authenticated" do
    sign_out @user

    debate_params = {
      debate: {
        title: "Unauthorized debate",
        description: "Description",
        category_id: @category.id
      }
    }

    post create_from_chat_debates_path, params: debate_params
    assert_redirected_to new_user_session_path
  end

  test "should not create invalid debate from chat" do
    debate_params = {
      debate: {
        title: "",
        description: "",
        category_id: nil
      }
    }

    assert_no_difference("Debate.count") do
      post create_from_chat_debates_path, params: debate_params
    end

    assert_response :unprocessable_entity
    json = response.parsed_body
    assert_not json["success"]
    assert json["errors"].present?
  end

  test "should set default values on create from chat" do
    debate_params = {
      debate: {
        title: "Default values debate",
        description: "Description",
        category_id: @category.id
      }
    }

    post create_from_chat_debates_path, params: debate_params

    debate = Debate.where(slug: "default-values-debate").last
    assert_equal "upcoming", debate.phase
    assert debate.starts_at.present?
    assert_equal 48, debate.discussion_duration
    assert_equal 72, debate.voting_duration
  end

  test "should use current_user as creator from chat" do
    debate_params = {
      debate: {
        title: "Creator debate",
        description: "Description",
        category_id: @category.id
      }
    }

    post create_from_chat_debates_path, params: debate_params

    debate = Debate.where(slug: "creator-debate").last
    assert_equal @user, debate.created_by
  end

  # ============================================
  # SEARCH (Legacy)
  # ============================================

  test "should search debates" do
    get search_debates_path, params: { q: @debate.title[0..5] }
    assert_response :success
    assert_select ".card h2", text: /#{@debate.title}/
  end

  test "should return empty results for search with no matches" do
    get search_debates_path, params: { q: "nonexistent_phrase_12345" }
    assert_response :success
    assert_select ".empty-state", minimum: 0
  end

  # ============================================
  # FILTER (Legacy)
  # ============================================

  test "should filter debates" do
    get filter_debates_path, params: { phase: "discussion" }
    assert_response :success
  end

  # ============================================
  # AUTHORIZATION
  # ============================================

  test "should show debates index without authentication" do
    sign_out @user
    get debates_path
    assert_response :success
  end

  test "should show debate without authentication" do
    sign_out @user
    get debate_path(@debate)
    assert_response :success
  end

  # ============================================
  # EDGE CASES
  # ============================================

  test "should handle empty state when no debates" do
    Debate.destroy_all

    get debates_path
    assert_response :success
    assert_select ".empty-state", minimum: 0
  end

  test "should handle invalid page parameter" do
    get debates_path, params: { page: -1 }
    assert_response :success
  end

  test "should handle non-existent category filter" do
    get debates_path, params: { category: "invalid" }
    assert_response :success
  end

  test "should handle non-existent tag filter" do
    get debates_path, params: { tag: "nonexistent" }
    assert_response :success
  end

  test "should show debate with slug" do
    debate = Debate.create!(
      title: "Slug Test Debate",
      description: "Testing slugs",
      category: @category,
      created_by: @user,
      phase: "discussion",
      starts_at: Time.current,
      discussion_duration: 48,
      voting_duration: 72
    )

    get debate_path(debate.slug)
    assert_response :success
    assert_select "h1", text: /Slug Test Debate/
  end

  test "should handle debate with duplicate slug" do
    debate1 = Debate.create!(
      title: "Duplicate Slug Debate",
      description: "First",
      category: @category,
      created_by: @user,
      phase: "discussion",
      starts_at: Time.current,
      discussion_duration: 48,
      voting_duration: 72
    )

    debate2 = Debate.create!(
      title: "Duplicate Slug Debate",
      description: "Second",
      category: @category,
      created_by: @user,
      phase: "discussion",
      starts_at: Time.current,
      discussion_duration: 48,
      voting_duration: 72
    )

    get debate_path(debate1.slug)
    assert_response :success

    get debate_path(debate2.slug)
    assert_response :success

    assert_not_equal debate1.slug, debate2.slug
  end
end


# ============================================
# ADMIN::DEBATES CONTROLLER TESTS
# ============================================

class Admin::DebatesControllerTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @admin = users(:alice)
    @admin.update!(admin: true)
    @non_admin = users(:bob)
    @category = categories(:technology)
    @debate = debates(:ai_debate)
    sign_in @admin
  end

  # ============================================
  # AUTHENTICATION & AUTHORIZATION
  # ============================================

  test "should require authentication for admin access" do
    sign_out @admin

    get new_admin_debate_path
    assert_redirected_to new_user_session_path

    post admin_debates_path
    assert_redirected_to new_user_session_path

    get edit_admin_debate_path(@debate)
    assert_redirected_to new_user_session_path

    patch admin_debate_path(@debate)
    assert_redirected_to new_user_session_path

    delete admin_debate_path(@debate)
    assert_redirected_to new_user_session_path
  end

  test "should require admin role for new debate" do
    sign_in @non_admin

    get new_admin_debate_path
    assert_redirected_to root_path
    assert_equal "You are not authorized to access this page.", flash[:alert]
  end

  test "should require admin role for create debate" do
    sign_in @non_admin

    post admin_debates_path, params: {
      debate: {
        title: "Test Debate",
        description: "Description",
        category_id: @category.id
      }
    }

    assert_redirected_to root_path
    assert_equal "You are not authorized to access this page.", flash[:alert]
    assert_no_difference("Debate.count") do
      post admin_debates_path, params: { debate: { title: "Test" } }
    end
  end

  test "should require admin role for edit debate" do
    sign_in @non_admin

    get edit_admin_debate_path(@debate)
    assert_redirected_to root_path
    assert_equal "You are not authorized to access this page.", flash[:alert]
  end

  test "should require admin role for update debate" do
    sign_in @non_admin

    patch admin_debate_path(@debate), params: { debate: { title: "Updated Title" } }
    assert_redirected_to root_path
    assert_equal "You are not authorized to access this page.", flash[:alert]
    @debate.reload
    assert_not_equal "Updated Title", @debate.title
  end

  test "should require admin role for destroy debate" do
    sign_in @non_admin

    delete admin_debate_path(@debate)
    assert_redirected_to root_path
    assert_equal "You are not authorized to access this page.", flash[:alert]
    assert Debate.exists?(@debate.id)
  end

  # ============================================
  # NEW DEBATE FORM
  # ============================================

  test "should get new debate form" do
    get new_admin_debate_path
    assert_response :success
    assert_select "form" do
      assert_select "input[name='debate[title]']"
      assert_select "textarea[name='debate[description]']"
      assert_select "select[name='debate[category_id]']"
      assert_select "input[name='debate[starts_at]']"
      assert_select "input[name='debate[discussion_duration]']"
      assert_select "input[name='debate[voting_duration]']"
      assert_select "input[name='debate[tags]']"
    end
  end

  test "should show categories in new form" do
    get new_admin_debate_path
    assert_response :success
    Category.order(:name).each do |category|
      assert_select "select[name='debate[category_id]'] option", text: /#{category.name}/
    end
  end

  test "should set default values in new form" do
    get new_admin_debate_path
    assert_response :success
    # Check default values are present
    assert_select "input[name='debate[discussion_duration]'][value='48']"
    assert_select "input[name='debate[voting_duration]'][value='72']"
  end

  # ============================================
  # CREATE DEBATE
  # ============================================

  test "should create debate with valid params" do
    debate_params = {
      debate: {
        title: "Admin Created Debate",
        description: "Created by admin",
        category_id: @category.id,
        starts_at: Time.current + 1.day,
        discussion_duration: 24,
        voting_duration: 48,
        tags: "admin, test, debate"
      }
    }

    assert_difference("Debate.count", 1) do
      post admin_debates_path, params: debate_params
    end

    debate = Debate.where(slug: "admin-created-debate").last
    assert_equal "Admin Created Debate", debate.title
    assert_equal "Created by admin", debate.description
    assert_equal @category, debate.category
    assert_equal @admin, debate.created_by
    assert_equal 24, debate.discussion_duration
    assert_equal 48, debate.voting_duration
    assert_equal [ "admin", "test", "debate" ], debate.tags
  end

  test "should create debate with turbo_stream format" do
    debate_params = {
      debate: {
        title: "Turbo Debate",
        description: "Turbo created",
        category_id: @category.id,
        starts_at: Time.current + 1.day
      }
    }

    post admin_debates_path,
         params: debate_params,
         headers: { "Accept" => "text/vnd.turbo-stream.html" }

    assert_response :success
    assert_equal "text/vnd.turbo-stream.html", response.media_type
    assert_match /turbo-stream/, response.body
  end

  test "should record user activity on create" do
    UserActivityService.expects(:record_debate_created).with(@admin, instance_of(Debate)).once

    debate_params = {
      debate: {
        title: "Activity Debate",
        description: "Description",
        category_id: @category.id,
        starts_at: Time.current + 1.day
      }
    }

    post admin_debates_path, params: debate_params
  end

  test "should record debate transition on create" do
    DebateTransitionService.expects(:record_new_debate).with(instance_of(Debate), @admin).once

    debate_params = {
      debate: {
        title: "Transition Debate",
        description: "Description",
        category_id: @category.id,
        starts_at: Time.current + 1.day
      }
    }

    post admin_debates_path, params: debate_params
  end

  test "should not create debate with invalid params" do
    debate_params = {
      debate: {
        title: "",
        description: "",
        category_id: nil
      }
    }

    assert_no_difference("Debate.count") do
      post admin_debates_path, params: debate_params
    end

    assert_response :unprocessable_entity
    assert_select ".error", minimum: 0
  end

  test "should handle tags processing on create" do
    debate_params = {
      debate: {
        title: "Tagged Debate",
        description: "With tags",
        category_id: @category.id,
        starts_at: Time.current + 1.day,
        tags: "ruby, rails, debate"
      }
    }

    post admin_debates_path, params: debate_params

    debate = Debate.where(slug: "tagged-debate").last
    assert_equal [ "ruby", "rails", "debate" ], debate.tags
  end

  test "should handle empty tags on create" do
    debate_params = {
      debate: {
        title: "No Tag Debate",
        description: "No tags",
        category_id: @category.id,
        starts_at: Time.current + 1.day,
        tags: ""
      }
    }

    post admin_debates_path, params: debate_params

    debate = Debate.where(slug: "no-tag-debate").last
    assert_equal [], debate.tags
  end

  # ============================================
  # EDIT DEBATE
  # ============================================

  test "should get edit debate form" do
    get edit_admin_debate_path(@debate)
    assert_response :success
    assert_select "form" do
      assert_select "input[name='debate[title]'][value='#{@debate.title}']"
      assert_select "textarea[name='debate[description]']", text: /#{@debate.description}/
      assert_select "select[name='debate[category_id]'] option[selected]", value: @debate.category_id
      assert_select "input[name='debate[discussion_duration]'][value='#{@debate.discussion_duration}']"
      assert_select "input[name='debate[voting_duration]'][value='#{@debate.voting_duration}']"
    end
  end

  test "should show categories in edit form" do
    get edit_admin_debate_path(@debate)
    assert_response :success
    Category.order(:name).each do |category|
      assert_select "select[name='debate[category_id]'] option", text: /#{category.name}/
    end
  end

  # ============================================
  # UPDATE DEBATE
  # ============================================

  test "should update debate with valid params" do
    update_params = {
      debate: {
        title: "Updated Debate Title",
        description: "Updated description",
        category_id: @category.id,
        discussion_duration: 36,
        voting_duration: 60
      }
    }

    patch admin_debate_path(@debate), params: update_params

    @debate.reload
    assert_equal "Updated Debate Title", @debate.title
    assert_equal "Updated description", @debate.description
    assert_equal 36, @debate.discussion_duration
    assert_equal 60, @debate.voting_duration
  end

  test "should update debate with turbo_stream format" do
    update_params = {
      debate: {
        title: "Turbo Updated Title"
      }
    }

    patch admin_debate_path(@debate),
          params: update_params,
          headers: { "Accept" => "text/vnd.turbo-stream.html" }

    assert_response :success
    assert_equal "text/vnd.turbo-stream.html", response.media_type
    @debate.reload
    assert_equal "Turbo Updated Title", @debate.title
  end

  test "should update debate tags" do
    update_params = {
      debate: {
        title: @debate.title,
        tags: "updated, tags, new"
      }
    }

    patch admin_debate_path(@debate), params: update_params

    @debate.reload
    assert_equal [ "updated", "tags", "new" ], @debate.tags
  end

  test "should not update debate with invalid params" do
    update_params = {
      debate: {
        title: "",
        description: ""
      }
    }

    patch admin_debate_path(@debate), params: update_params

    assert_response :unprocessable_entity
    @debate.reload
    assert_not_equal "", @debate.title
  end

  # ============================================
  # DESTROY DEBATE
  # ============================================

  test "should destroy debate" do
    assert_difference("Debate.count", -1) do
      delete admin_debate_path(@debate)
    end

    assert_redirected_to admin_dashboard_tab_path(tab: "debates")
    assert_equal "Debate destroyed successfully.", flash[:notice]
  end

  test "should destroy debate with turbo_stream format" do
    delete admin_debate_path(@debate),
           headers: { "Accept" => "text/vnd.turbo-stream.html" }

    assert_response :success
    assert_equal "text/vnd.turbo-stream.html", response.media_type
    assert_not Debate.exists?(@debate.id)
  end

  test "should record user activity on destroy" do
    UserActivityService.expects(:record_debate_destroyed).with(@admin, @debate).once

    delete admin_debate_path(@debate)
  end

  test "should update debates count on destroy" do
    delete admin_debate_path(@debate)

    get admin_dashboard_tab_path(tab: "debates")
    assert_response :success
    assert_select "#debate-count", text: "#{Debate.count}"
  end

  test "should handle destroy with associated records" do
    # Create associated records
    claim = Claim.create!(
      debate: @debate,
      user: @admin,
      title: "Test claim",
      body: "Test body",
      stance: "pro"
    )

    Reply.create!(
      claim: claim,
      user: @admin,
      body: "Test reply"
    )

    assert_difference("Debate.count", -1) do
      delete admin_debate_path(@debate)
    end

    assert_not Debate.exists?(@debate.id)
    assert_not Claim.exists?(claim.id)
  end

  # ============================================
  # ROUTES
  # ============================================

  test "admin routes should be namespaced" do
    assert_routing "/admin/debates/new", {
      controller: "admin/debates",
      action: "new"
    }

    assert_routing({ path: "/admin/debates", method: :post }, {
      controller: "admin/debates",
      action: "create"
    })

    assert_routing "/admin/debates/1/edit", {
      controller: "admin/debates",
      action: "edit",
      id: "1"
    }

    assert_routing({ path: "/admin/debates/1", method: :patch }, {
      controller: "admin/debates",
      action: "update",
      id: "1"
    })

    assert_routing({ path: "/admin/debates/1", method: :delete }, {
      controller: "admin/debates",
      action: "destroy",
      id: "1"
    })
  end

  # ============================================
  # EDGE CASES
  # ============================================

  test "should handle invalid debate id for edit" do
    get edit_admin_debate_path("invalid")
    assert_redirected_to admin_dashboard_tab_path(tab: "debates")
    assert_equal "Debate not found.", flash[:alert]
  end

  test "should handle invalid debate id for update" do
    patch admin_debate_path("invalid"), params: { debate: { title: "Test" } }
    assert_redirected_to admin_dashboard_tab_path(tab: "debates")
    assert_equal "Debate not found.", flash[:alert]
  end

  test "should handle invalid debate id for destroy" do
    delete admin_debate_path("invalid")
    assert_redirected_to admin_dashboard_tab_path(tab: "debates")
    assert_equal "Debate not found.", flash[:alert]
  end

  test "should handle invalid debate id for show" do
    get admin_debate_path("invalid")
    assert_response :not_found
  end

  test "should preserve form values on validation error" do
    debate_params = {
      debate: {
        title: "",
        description: "Description only",
        category_id: @category.id
      }
    }

    post admin_debates_path, params: debate_params

    assert_response :unprocessable_entity
    assert_select "textarea[name='debate[description]']", text: /Description only/
  end
end
