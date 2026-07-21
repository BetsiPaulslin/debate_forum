# db/seeds.rb

# ============================================
# 1. USERS
# ============================================

users_data = [
  {
    email: "alice@example.com",
    username: "alice_wonder",
    first_name: "Alice",
    last_name: "Wonder",
    password: "password123",
    admin: false,
    active: true,
    biography: "Passionate about AI ethics and future tech.",
    contribution_philosophy: "Seek truth through respectful debate."
  },
  {
    email: "bob@example.com",
    username: "bob_constructor",
    first_name: "Bob",
    last_name: "Builder",
    password: "password123",
    admin: false,
    active: true,
    biography: "Software engineer with 10 years of experience.",
    contribution_philosophy: "Code is law, but debate refines it."
  },
  {
    email: "carol@example.com",
    username: "carol_scientist",
    first_name: "Carol",
    last_name: "Scientist",
    password: "password123",
    admin: false,
    active: true,
    biography: "PhD in Computer Science, focusing on AI.",
    contribution_philosophy: "Evidence-based arguments only."
  },
  {
    email: "dave@example.com",
    username: "dave_moderator",
    first_name: "Dave",
    last_name: "Moderator",
    password: "password123",
    admin: true,
    active: true,
    biography: "Platform moderator and debate enthusiast.",
    contribution_philosophy: "Fair and balanced moderation."
  }
]

users = []
users_data.each do |user_data|
  begin
    user = User.find_or_create_by!(email: user_data[:email]) do |u|
      u.username = user_data[:username]
      u.first_name = user_data[:first_name]
      u.last_name = user_data[:last_name]
      u.password = user_data[:password]
      u.admin = user_data[:admin]
      u.active = user_data[:active]
      u.biography = user_data[:biography]
      u.contribution_philosophy = user_data[:contribution_philosophy]
      u.notification_preferences = {
        "debate_invitation" => true,
        "reply" => true,
        "mention" => true,
        "voting_phase" => true,
        "verdict_announcement" => true,
        "moderator_announcement" => true,
        "pending_reply" => true,
        "pending_vote" => true
      }
    end
    users << user
    print "."
  rescue => e
    puts "\n⚠️ Failed to create user: #{user_data[:email]} - #{e.message}"
    next
  end
end

alice, bob, carol, dave = users
puts "\n✅ Created #{User.count} users"

# ============================================
# 2. CATEGORIES
# ============================================

categories_data = [
  { name: "Technology", slug: "technology", description: "Debates about technology and innovation." },
  { name: "Science", slug: "science", description: "Scientific discoveries and theories." },
  { name: "Politics", slug: "politics", description: "Political discourse and policy." },
  { name: "Philosophy", slug: "philosophy", description: "Deep philosophical questions." },
  { name: "AI & Ethics", slug: "ai-ethics", description: "Ethical implications of artificial intelligence." }
]

categories = []
categories_data.each do |cat_data|
  begin
    category = Category.find_or_create_by!(slug: cat_data[:slug]) do |c|
      c.name = cat_data[:name]
      c.description = cat_data[:description]
    end
    categories << category
    print "."
  rescue => e
    puts "\n⚠️ Failed to create category: #{cat_data[:name]} - #{e.message}"
    next
  end
end

tech_cat, science_cat, politics_cat, philosophy_cat, ai_ethics_cat = categories
puts "\n✅ Created #{Category.count} categories"

# ============================================
# 3. DEBATES
# ============================================

debates_data = [
  {
    title: "Should AI replace software engineers?",
    description: "With the rise of AI coding assistants, will software engineers become obsolete?",
    category: tech_cat,
    created_by: alice,
    phase: "discussion",
    starts_at: 2.days.ago,
    discussion_duration: 48,
    voting_duration: 72
  },
  {
    title: "Future of AI in Scientific Discovery",
    description: "Can AI accelerate scientific breakthroughs in medicine, physics, and chemistry?",
    category: ai_ethics_cat,
    created_by: bob,
    phase: "voting",
    starts_at: 5.days.ago,
    discussion_duration: 48,
    voting_duration: 72
  },
  {
    title: "Should Ruby on Rails still be taught in 2026?",
    description: "Is Rails still relevant for modern web development education?",
    category: tech_cat,
    created_by: carol,
    phase: "verdict",
    starts_at: 10.days.ago,
    discussion_duration: 48,
    voting_duration: 72,
    verdict: "Yes, Rails remains a valuable framework for teaching MVC concepts."
  },
  {
    title: "Climate Change: Is it too late?",
    description: "Have we passed the tipping point for climate change reversal?",
    category: science_cat,
    created_by: dave,
    phase: "discussion",
    starts_at: 1.day.ago,
    discussion_duration: 48,
    voting_duration: 72
  },
  {
    title: "Remote Work vs Office Culture",
    description: "Which work model is more productive and sustainable?",
    category: politics_cat,
    created_by: alice,
    phase: "upcoming",
    starts_at: 2.days.from_now,
    discussion_duration: 48,
    voting_duration: 72
  }
]

debates = []
debates_data.each do |debate_data|
  begin
    debate = Debate.find_or_create_by!(title: debate_data[:title]) do |d|
      d.description = debate_data[:description]
      d.category = debate_data[:category]
      d.created_by = debate_data[:created_by]
      d.phase = debate_data[:phase]
      d.starts_at = debate_data[:starts_at]
      d.discussion_duration = debate_data[:discussion_duration]
      d.voting_duration = debate_data[:voting_duration]
      d.verdict = debate_data[:verdict] if debate_data[:verdict].present?
    end
    debates << debate
    print "."
  rescue => e
    puts "\n⚠️ Failed to create debate: #{debate_data[:title]} - #{e.message}"
    next
  end
end

debate_ai, debate_science, debate_rails, debate_climate, debate_remote = debates
puts "\n✅ Created #{Debate.count} debates"

# ============================================
# 4. DEBATE PARTICIPANTS
# ============================================

debate_participants_data = [
  { user: alice, debate: debate_ai },
  { user: bob, debate: debate_ai },
  { user: carol, debate: debate_ai },
  { user: dave, debate: debate_ai },

  { user: alice, debate: debate_science },
  { user: bob, debate: debate_science },
  { user: carol, debate: debate_science },

  { user: alice, debate: debate_rails },
  { user: carol, debate: debate_rails },
  { user: dave, debate: debate_rails },

  { user: bob, debate: debate_climate },
  { user: carol, debate: debate_climate },
  { user: dave, debate: debate_climate },

  { user: bob, debate: debate_remote },
  { user: carol, debate: debate_remote },
  { user: dave, debate: debate_remote }
]

debate_participants_data.each do |data|
  begin
    DebateParticipant.find_or_create_by!(
      user: data[:user],
      debate: data[:debate]
    )
    print "."
  rescue => e
    puts "\n⚠️ Failed to create debate participant for user: #{data[:user]&.email}, debate: #{data[:debate]&.title} - #{e.message}"
    next
  end
end

puts "\n✅ Created #{DebateParticipant.count} debate participants"

# ============================================
# 5. CLAIMS
# ============================================

claims_data = [
  # Debate: AI replacing engineers
  {
    debate: debate_ai,
    user: alice,
    stance: "pro",
    title: "AI will augment, not replace",
    body: "AI will handle repetitive tasks, allowing engineers to focus on higher-level problem solving. We'll see increased productivity, not unemployment."
  },
  {
    debate: debate_ai,
    user: bob,
    stance: "con",
    title: "Massive job displacement inevitable",
    body: "Historically, automation has always displaced workers. AI coding will be no different. Junior positions will be hit hardest."
  },
  {
    debate: debate_ai,
    user: carol,
    stance: "pro",
    title: "New roles will emerge",
    body: "Just as calculators didn't eliminate mathematicians, AI won't eliminate engineers. New roles like AI trainers and prompt engineers will emerge."
  },

  # Debate: Future of AI in Science
  {
    debate: debate_science,
    user: bob,
    stance: "pro",
    title: "AI is revolutionizing drug discovery",
    body: "AI is already accelerating drug discovery by predicting molecular interactions months faster than traditional methods."
  },
  {
    debate: debate_science,
    user: carol,
    stance: "pro",
    title: "Data analysis at unprecedented scale",
    body: "AI enables analysis of massive datasets that humans simply cannot process, leading to discoveries in astronomy, genomics, and climate science."
  },
  {
    debate: debate_science,
    user: alice,
    stance: "con",
    title: "Interpretability remains a challenge",
    body: "AI can find patterns but cannot explain why. This lack of interpretability limits its usefulness in scientific discovery."
  },

  # Debate: Ruby on Rails
  {
    debate: debate_rails,
    user: carol,
    stance: "pro",
    title: "Rails is still the best for startups",
    body: "Rails' convention over configuration approach allows startups to ship products faster than any other framework."
  },
  {
    debate: debate_rails,
    user: alice,
    stance: "con",
    title: "JavaScript frameworks dominate",
    body: "The job market favors React and Node.js developers. Teaching Rails is doing students a disservice for their careers."
  }
]

claims = []
claims_data.each do |claim_data|
  begin
    claim = Claim.find_or_create_by!(
      debate: claim_data[:debate],
      user: claim_data[:user],
      title: claim_data[:title]
    ) do |c|
      c.body = claim_data[:body]
      c.stance = claim_data[:stance]
    end
    claims << claim
    print "."
  rescue => e
    puts "\n⚠️ Failed to create claim: #{claim_data[:title]} - #{e.message}"
    next
  end
end

claim_1, claim_2, claim_3, claim_4, claim_5, claim_6, claim_7, claim_8 = claims
puts "\n✅ Created #{Claim.count} claims"

# ============================================
# 6. DISCUSSION VOTES (Up/Down: 1 or -1)
# ============================================

discussion_votes_data = [
  # AI debate
  { user: alice, claim: claim_2, value: 1 },
  { user: alice, claim: claim_3, value: 1 },
  { user: bob, claim: claim_1, value: 1 },
  { user: bob, claim: claim_3, value: -1 },
  { user: carol, claim: claim_1, value: 1 },
  { user: carol, claim: claim_2, value: -1 },
  { user: dave, claim: claim_1, value: 1 },
  { user: dave, claim: claim_2, value: 1 },
  { user: dave, claim: claim_3, value: 1 },

  # Science debate
  { user: alice, claim: claim_5, value: 1 },
  { user: bob, claim: claim_4, value: 1 },
  { user: carol, claim: claim_4, value: -1 },
  { user: dave, claim: claim_5, value: 1 },

  # Rails debate
  { user: alice, claim: claim_8, value: -1 },
  { user: carol, claim: claim_7, value: 1 },
  { user: dave, claim: claim_7, value: 1 }
]

discussion_votes_data.each do |data|
  begin
    DiscussionVote.find_or_create_by!(
      user: data[:user],
      claim: data[:claim]
    ) do |v|
      v.value = data[:value]
    end
    print "."
  rescue => e
    puts "\n⚠️ Failed to create discussion vote for user: #{data[:user]&.email}, claim: #{data[:claim]&.title} - #{e.message}"
    next
  end
end

puts "\n✅ Created #{DiscussionVote.count} discussion votes"

# ============================================
# 7. FINAL VOTES (Score: 1-4)
# ============================================

final_votes_data = [
  # AI debate
  { user: alice, claim: claim_1, score: 4 },
  { user: bob, claim: claim_2, score: 4 },
  { user: carol, claim: claim_1, score: 4 },
  { user: dave, claim: claim_2, score: 3 },
  { user: dave, claim: claim_1, score: 3 },
  { user: carol, claim: claim_3, score: 4 },
  { user: bob, claim: claim_3, score: 2 },
  { user: alice, claim: claim_3, score: 3 },

  # Science debate
  { user: alice, claim: claim_4, score: 4 },
  { user: bob, claim: claim_4, score: 3 },
  { user: carol, claim: claim_4, score: 4 },
  { user: dave, claim: claim_4, score: 4 },
  { user: alice, claim: claim_5, score: 3 },
  { user: bob, claim: claim_5, score: 3 },
  { user: carol, claim: claim_5, score: 4 },
  { user: dave, claim: claim_5, score: 3 },

  # Rails debate
  { user: alice, claim: claim_7, score: 3 },
  { user: carol, claim: claim_8, score: 2 },
  { user: dave, claim: claim_7, score: 3 },
  { user: carol, claim: claim_7, score: 4 }
]

final_votes_data.each do |data|
  begin
    FinalVote.find_or_create_by!(
      user: data[:user],
      claim: data[:claim]
    ) do |v|
      v.score = data[:score]
    end
    print "."
  rescue => e
    puts "\n⚠️ Failed to create final vote for user: #{data[:user]&.email}, claim: #{data[:claim]&.title} - #{e.message}"
    next
  end
end

puts "\n✅ Created #{FinalVote.count} final votes"

# ============================================
# 8. NOTIFICATIONS
# ============================================

notifications_data = [
  # Pending Reply Notifications (Discussion Phase)
  {
    user: bob,
    category: "pending_reply",
    notifiable: debate_ai,
    triggered_by: debate_ai.created_by,
    message: "You haven't replied to \"Should AI replace software engineers?\" yet",
    read_at: nil,
    metadata: { debate_title: debate_ai.title, phase: "discussion" }
  },
  {
    user: carol,
    category: "pending_reply",
    notifiable: debate_climate,
    triggered_by: debate_climate.created_by,
    message: "You haven't replied to \"Climate Change: Is it too late?\" yet",
    read_at: nil,
    metadata: { debate_title: debate_climate.title, phase: "discussion" }
  },

  # Pending Vote Notifications (Voting Phase)
  {
    user: alice,
    category: "pending_vote",
    notifiable: debate_science,
    triggered_by: debate_science.created_by,
    message: "You haven't voted in \"Future of AI in Scientific Discovery\" yet",
    read_at: nil,
    metadata: { debate_title: debate_science.title, phase: "voting" }
  },
  {
    user: dave,
    category: "pending_vote",
    notifiable: debate_science,
    triggered_by: debate_science.created_by,
    message: "You haven't voted in \"Future of AI in Scientific Discovery\" yet",
    read_at: nil,
    metadata: { debate_title: debate_science.title, phase: "voting" }
  },

  # Read (completed) Notifications
  {
    user: alice,
    category: "pending_reply",
    notifiable: debate_rails,
    triggered_by: debate_rails.created_by,
    message: "You haven't replied to \"Should Ruby on Rails still be taught in 2026?\" yet",
    read_at: 3.days.ago,
    metadata: { debate_title: debate_rails.title, phase: "discussion" }
  },
  {
    user: alice,
    category: "pending_vote",
    notifiable: debate_rails,
    triggered_by: debate_rails.created_by,
    message: "You haven't voted in \"Should Ruby on Rails still be taught in 2026?\" yet",
    read_at: 2.days.ago,
    metadata: { debate_title: debate_rails.title, phase: "voting" }
  },

  # Reply Notifications
  {
    user: alice,
    category: "reply",
    notifiable: claim_2,
    triggered_by: bob,
    message: "Bob replied to your claim in \"Should AI replace software engineers?\"",
    read_at: nil,
    metadata: { claim_title: claim_2.title, debate_title: claim_2.debate.title }
  },
  {
    user: carol,
    category: "reply",
    notifiable: claim_4,
    triggered_by: alice,
    message: "Alice replied to your claim in \"Future of AI in Scientific Discovery\"",
    read_at: nil,
    metadata: { claim_title: claim_4.title, debate_title: claim_4.debate.title }
  },

  # Mention Notifications
  {
    user: bob,
    category: "mention",
    notifiable: claim_1,
    triggered_by: carol,
    message: "Carol mentioned you in \"AI will augment, not replace\"",
    read_at: nil,
    metadata: { claim_title: claim_1.title }
  },

  # Verdict Announcement
  {
    user: carol,
    category: "verdict_announcement",
    notifiable: debate_rails,
    triggered_by: dave,
    message: "Verdict published for \"Should Ruby on Rails still be taught in 2026?\"",
    read_at: nil,
    metadata: { debate_title: debate_rails.title, verdict: debate_rails.verdict }
  },

  # Voting Phase Notification
  {
    user: alice,
    category: "voting_phase",
    notifiable: debate_science,
    triggered_by: nil,
    message: "Voting phase has started for \"Future of AI in Scientific Discovery\"",
    read_at: nil,
    metadata: { debate_title: debate_science.title }
  },

  # Debate Invitation
  {
    user: carol,
    category: "debate_invitation",
    notifiable: debate_remote,
    triggered_by: alice,
    message: "Alice invited you to \"Remote Work vs Office Culture\"",
    read_at: nil,
    metadata: { debate_title: debate_remote.title }
  }
]

notifications_data.each do |data|
  begin
    Notification.find_or_create_by!(
      user: data[:user],
      category: data[:category],
      notifiable: data[:notifiable],
      message: data[:message]
    ) do |n|
      n.triggered_by = data[:triggered_by]
      n.read_at = data[:read_at]
      n.metadata = data[:metadata]
      n.priority = data[:priority] || "medium"
    end
    print "."
  rescue => e
    puts "\n⚠️ Failed to create notification for user: #{data[:user]&.email}, category: #{data[:category]} - #{e.message}"
    next
  end
end

puts "\n✅ Created #{Notification.count} notifications"

# ============================================
# SUMMARY
# ============================================

puts "\n" + "=" * 50
puts "✅ SEED COMPLETE"
puts "=" * 50
puts "📊 Summary:"
puts "  Users:                #{User.count}"
puts "  Categories:           #{Category.count}"
puts "  Debates:              #{Debate.count}"
puts "  Debate Participants:  #{DebateParticipant.count}"
puts "  Claims:               #{Claim.count}"
puts "  Discussion Votes:     #{DiscussionVote.count}"
puts "  Final Votes:          #{FinalVote.count}"
puts "  Notifications:        #{Notification.count}"
puts "=" * 50

# ============================================
# 9. SANITY CHECK - Query for "Continue Your Debates"
# ============================================

# puts "\n🔍 Continue Your Debates (Sample Query):"
# puts "-" * 40

pending_notifications = Notification
  .where(user: alice)
  .unread
  .pending_actions
  .recent

if pending_notifications.any?
  pending_notifications.each do |notification|
    puts "  📌 #{notification.message}"
    puts "     Action: #{notification.action_type}"
    puts "     Time remaining: #{notification.time_remaining || 'N/A'}"
    puts "     Debate: #{notification.notifiable&.title}"
    puts "  #{'-' * 40}"
  end
else
  puts "  No pending notifications for Alice"
end

puts "\n✅ Seed completed successfully!"
