# test/controllers/pages_controller_test.rb

require "test_helper"

# ============================================
# ABOUT PAGE TESTS
# ============================================

class PagesControllerAboutTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @user = users(:alice)
  end

  # ============================================
  # Page Rendering
  # ============================================

  test "should show about page" do
    get about_path
    assert_response :success
    assert_select "h1", /About/
    assert_select "h1 span", /Debate Forum/
  end

  test "about page should show mission section" do
    get about_path
    assert_response :success
    assert_select "h2", text: /Our Mission/
    assert_select "p", text: /Debate Forum was created/
  end

  test "about page should show how it works section" do
    get about_path
    assert_response :success
    assert_select "h2", text: /How It Works/
    assert_select "h3", text: /Start a Debate/
    assert_select "h3", text: /Submit Claims/
    assert_select "h3", text: /Vote & Verdict/
  end

  test "about page should show values section" do
    get about_path
    assert_response :success
    assert_select "h2", text: /Our Values/
    assert_select "h3", text: /Critical Thinking/
    assert_select "h3", text: /Respectful Discourse/
    assert_select "h3", text: /Learning Together/
    assert_select "h3", text: /Open Community/
  end

  test "about page should show CTA section" do
    get about_path
    assert_response :success
    assert_select "a", text: /Sign up free/
    assert_select "a", text: /Learn more/
  end

  # ============================================
  # Stats Display
  # ============================================

  test "about page should show stats" do
    get about_path
    assert_response :success

    # Stats should be displayed
    assert_select ".stat-card", minimum: 1
    assert_select ".stat-card .number", minimum: 1
    assert_select ".stat-card .label", minimum: 1
  end

  test "about page should show total debates stat" do
    get about_path
    assert_response :success
    assert_select ".stat-card .label", text: /Debates/
    assert_select ".stat-card .number", text: /\d+/
  end

  test "about page should show total users stat" do
    get about_path
    assert_response :success
    assert_select ".stat-card .label", text: /Users/
    assert_select ".stat-card .number", text: /\d+/
  end

  test "about page should show total claims stat" do
    get about_path
    assert_response :success
    assert_select ".stat-card .label", text: /Claims/
    assert_select ".stat-card .number", text: /\d+/
  end

  test "about page should show total verdicts stat" do
    get about_path
    assert_response :success
    assert_select ".stat-card .label", text: /Verdicts/
    assert_select ".stat-card .number", text: /\d+/
  end

  test "about page should show total participants stat" do
    get about_path
    assert_response :success
    assert_select ".stat-card .label", text: /Participants/
    assert_select ".stat-card .number", text: /\d+/
  end

  test "about page should show total replies stat" do
    get about_path
    assert_response :success
    assert_select ".stat-card .label", text: /Replies/
    assert_select ".stat-card .number", text: /\d+/
  end

  # ============================================
  # Featured Verdicts
  # ============================================

  test "about page should show featured verdicts section" do
    get about_path
    assert_response :success
    assert_select "h2", text: /Featured Verdicts/
  end

  test "about page should show featured debate cards" do
    get about_path
    assert_response :success

    featured = Debate.where(phase: "verdict").order(created_at: :desc).limit(3)
    if featured.any?
      assert_select ".card", minimum: 1
      featured.each do |debate|
        assert_select ".text-lg.font-medium.text-primary", text: /#{debate.title}/
      end
    end
  end

  test "about page should show verdict summaries" do
    get about_path
    assert_response :success

    if Debate.where(phase: "verdict").any?
      assert_select ".text-secondary.text-sm", minimum: 1
    end
  end

  test "about page should show read verdict links" do
    get about_path
    assert_response :success

    if Debate.where(phase: "verdict").any?
      assert_select "a", text: /Read full verdict/, minimum: 1
    end
  end

  # ============================================
  # Top Contributors
  # ============================================

  test "about page should show top contributors section" do
    get about_path
    assert_response :success
    assert_select "h2", text: /Top Contributors/
  end

  test "about page should show contributor names" do
    get about_path
    assert_response :success

    top_contributors = User.joins(:claims).group(:id).order("COUNT(claims.id) DESC").limit(5)
    top_contributors.each do |user|
      assert_select ".text-sm.font-medium.text-primary", text: /#{user.display_name}/
    end
  end

  test "about page should show contributor claim counts" do
    get about_path
    assert_response :success

    if User.joins(:claims).any?
      assert_select ".text-xs.text-muted", text: /\d+ claims/, minimum: 1
    end
  end

  test "about page should show contributor rankings" do
    get about_path
    assert_response :success

    if User.joins(:claims).any?
      assert_select ".text-xs.text-gold", text: /#\d+/, minimum: 1
    end
  end

  # ============================================
  # Navigation
  # ============================================

  test "about page should show navigation bar" do
    get about_path
    assert_response :success
    assert_select "nav", minimum: 1
  end

  test "about page should show footer" do
    get about_path
    assert_response :success
    assert_select "footer", minimum: 1
    assert_select "footer a", text: /Guidelines/
    assert_select "footer a", text: /Privacy/
    assert_select "footer a", text: /Terms/
    assert_select "footer a", text: /About/
  end

  test "about page should show footer links" do
    get about_path
    assert_response :success
    assert_select "footer a", text: /Guidelines/
    assert_select "footer a", text: /Privacy/
    assert_select "footer a", text: /Terms/
  end

  # ============================================
  # Edge Cases
  # ============================================

  test "about page should handle no featured verdicts" do
    Debate.where(phase: "verdict").destroy_all

    get about_path
    assert_response :success
    assert_select "h2", text: /Featured Verdicts/
    # Should still render, possibly with no cards
  end

  test "about page should handle no top contributors" do
    Claim.destroy_all

    get about_path
    assert_response :success
    assert_select "h2", text: /Top Contributors/
    # Should still render, possibly with no contributors
  end

  test "about page should handle zero stats" do
    # Delete all data
    Debate.destroy_all
    ModerationReport.destroy_all
    Notification.destroy_all
    User.where.not(id: users(:alice).id).destroy_all
    Claim.destroy_all
    Reply.destroy_all
    DebateParticipant.destroy_all

    get about_path
    assert_response :success
    assert_select ".stat-card .number", text: /0/, minimum: 1
  end

  test "about page should show correct debate count" do
    expected_count = Debate.count

    get about_path
    assert_response :success
    assert_select ".stat-card .label", text: /Debates/
    assert_select ".stat-card .number", text: /#{expected_count}/
  end

  test "about page should show correct user count" do
    expected_count = User.count

    get about_path
    assert_response :success
    assert_select ".stat-card .label", text: /Users/
    assert_select ".stat-card .number", text: /#{expected_count}/
  end
end


# ============================================
# STATIC PAGES TESTS
# ============================================

class PagesControllerStaticTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  # ============================================
  # Guidelines Page
  # ============================================

  test "should show guidelines page" do
    get guidelines_path
    assert_response :success
    assert_select "h1", /Community Guidelines/
    assert_select "h1 span", /Guidelines/
  end

  test "guidelines page should show all guidelines" do
    get guidelines_path
    assert_response :success

    guidelines = [
      "Be Respectful",
      "Use Evidence",
      "Stay On Topic",
      "Listen to Understand",
      "Be Constructive",
      "No Spam",
      "Report Issues"
    ]

    guidelines.each do |guideline|
      assert_select "h3", text: /#{guideline}/
    end
  end

  test "guidelines page should show consequences section" do
    get guidelines_path
    assert_response :success
    assert_select "h3", text: /Consequences of Violations/
    assert_select "li", text: /First violation: Warning/
    assert_select "li", text: /Second violation: Temporary suspension/
    assert_select "li", text: /Repeated violations: Permanent ban/
  end

  test "guidelines page should show navigation" do
    get guidelines_path
    assert_response :success
    assert_select "nav", minimum: 1
    assert_select "footer", minimum: 1
  end

  # ============================================
  # Terms Page
  # ============================================

  test "should show terms page" do
    get terms_path
    assert_response :success
    assert_select "h1", /Terms of Service/
    assert_select "h1 span", /Service/
  end

  test "terms page should show all sections" do
    get terms_path
    assert_response :success

    sections = [
      "Acceptance of Terms",
      "User Accounts",
      "User Content",
      "Prohibited Conduct",
      "Moderation",
      "Intellectual Property",
      "Disclaimer",
      "Termination",
      "Changes to Terms",
      "Contact"
    ]

    sections.each do |section|
      assert_select "h3", text: /#{section}/
    end
  end

  test "terms page should show contact email" do
    get terms_path
    assert_response :success
    assert_select "a[href='mailto:support@debate-forum.com']", text: /support@debate-forum.com/
  end

  # ============================================
  # Privacy Page
  # ============================================

  test "should show privacy page" do
    get privacy_path
    assert_response :success
    assert_select "h1", /Privacy Policy/
    assert_select "h1 span", /Policy/
  end

  test "privacy page should show all sections" do
    get privacy_path
    assert_response :success

    sections = [
      "Information We Collect",
      "How We Use Your Data",
      "Data Security",
      "Third-Party Services",
      "Your Rights",
      "Contact"
    ]

    sections.each do |section|
      assert_select "h3", text: /#{section}/
    end
  end

  test "privacy page should show contact email" do
    get privacy_path
    assert_response :success
    assert_select "a[href='mailto:privacy@debate-forum.com']", text: /privacy@debate-forum.com/
  end

  # ============================================
  # Help Page
  # ============================================

  test "should show help page" do
    get help_path
    assert_response :success
    assert_select "h1", /Help Center/
    assert_select "h1 span", /⚡/
  end

  test "help page should show quick links" do
    get help_path
    assert_response :success

    links = [
      "Getting Started",
      "Debates",
      "Claims & Replies",
      "Account"
    ]

    links.each do |link|
      assert_select "a", text: /#{link}/
    end
  end

  test "help page should show Getting Started section" do
    get help_path
    assert_response :success
    assert_select "h2", text: /Getting Started/
    assert_select "h4", text: /What is Debate Forum?/
    assert_select "h4", text: /Do I need an account?/
    assert_select "h4", text: /Is it free?/
  end

  test "help page should show Debates section" do
    get help_path
    assert_response :success
    assert_select "h2", text: /Debates/
    assert_select "h4", text: /How do I start a debate?/
    assert_select "h4", text: /What are the phases of a debate?/
    assert_select "h4", text: /How long does a debate last?/
  end

  test "help page should show Claims & Replies section" do
    get help_path
    assert_response :success
    assert_select "h2", text: /Claims & Replies/
    assert_select "h4", text: /What is a claim?/
    assert_select "h4", text: /What are replies?/
    assert_select "h4", text: /How do I vote?/
  end

  test "help page should show Account section" do
    get help_path
    assert_response :success
    assert_select "h2", text: /Account/
    assert_select "h4", text: /How do I create an account?/
    assert_select "h4", text: /How do I edit my profile?/
    assert_select "h4", text: /How do I delete my account?/
  end

  test "help page should show Moderation section" do
    get help_path
    assert_response :success
    assert_select "h2", text: /Moderation/
    assert_select "h4", text: /How do I report something?/
    assert_select "h4", text: /What happens after I report?/
  end

  test "help page should show FAQ section" do
    get help_path
    assert_response :success
    assert_select "h2", text: /Frequently Asked Questions/
    assert_select "h4", text: /Can I edit my claim or reply after posting?/
    assert_select "h4", text: /What is the reputation system?/
    assert_select "h4", text: /What happens if I violate the guidelines?/
  end

  test "help page should show support section" do
    get help_path
    assert_response :success
    assert_select "h3", text: /Still need help?/
    assert_select "a", text: /Email Support/
    assert_select "a", text: /Community Guidelines/
  end

  test "help page should show search input" do
    get help_path
    assert_response :success
    assert_select "input[type='text'][placeholder='Search help articles...']", minimum: 1
  end

  # ============================================
  # Static Pages - Navigation
  # ============================================

  test "all static pages should show navigation" do
    [ guidelines_path, terms_path, privacy_path, help_path ].each do |path|
      get path
      assert_response :success
      assert_select "nav", minimum: 1
    end
  end

  test "all static pages should show footer" do
    [ guidelines_path, terms_path, privacy_path, help_path ].each do |path|
      get path
      assert_response :success
      assert_select "footer", minimum: 1
    end
  end

  test "all static pages should show footer links" do
    [ guidelines_path, terms_path, privacy_path, help_path ].each do |path|
      get path
      assert_response :success
      assert_select "footer a", text: /Guidelines/
      assert_select "footer a", text: /Privacy/
      assert_select "footer a", text: /Terms/
      assert_select "footer a", text: /About/
    end
  end
end
