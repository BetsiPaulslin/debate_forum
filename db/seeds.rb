# db/seeds.rb

# ============================================
# HELPER METHODS
# ============================================

def safe_create(model, attributes, &block)
  begin
    record = model.find_or_initialize_by(attributes)
    if record.new_record?
      yield(record) if block_given?
      record.save!
      print "."
    else
      print "·"
    end
    record
  rescue => e
    puts "\n⚠️ Failed to create #{model.name}: #{attributes.inspect}"
    puts "   Error: #{e.message}"
    nil
  end
end

def safe_create_with_association(model, attributes, association_attrs, &block)
  begin
    record = model.find_or_initialize_by(attributes)
    if record.new_record?
      association_attrs.each do |key, value|
        record.send("#{key}=", value) if value.present?
      end
      yield(record) if block_given?
      record.save!
      print "."
    else
      print "·"
    end
    record
  rescue => e
    puts "\n⚠️ Failed to create #{model.name}: #{attributes.inspect}"
    puts "   Error: #{e.message}"
    nil
  end
end

def safe_find_or_create(model, attributes)
  begin
    record = model.find_or_create_by!(attributes)
    print "."
    record
  rescue => e
    puts "\n⚠️ Failed to find/create #{model.name}: #{attributes.inspect}"
    puts "   Error: #{e.message}"
    nil
  end
end

# ============================================
# 1. CREATE AI SYSTEM USER
# ============================================

def create_ai_user
  puts "\n🤖 Creating AI System User..."

  begin
    ai_user = User.find_or_initialize_by(email: "ai@debate-forum.com")

    if ai_user.new_record?
      ai_user.username = "ai_moderator"
      ai_user.first_name = "AI"
      ai_user.last_name = "Moderator"
      ai_user.password = SecureRandom.hex(32)
      ai_user.admin = true
      ai_user.system_user = true
      ai_user.active = true
      ai_user.biography = "AI system account for automated moderation and platform services."
      ai_user.notification_preferences = {}
      ai_user.save!(validate: false)
      puts "  ✅ AI User created: #{ai_user.id}"
    elsif !ai_user.system_user?
      ai_user.update_columns(system_user: true, admin: true)
      puts "  ✅ AI User updated: #{ai_user.id}"
    else
      puts "  ✅ AI User exists: #{ai_user.id}"
    end

    ai_user
  rescue => e
    puts "  ❌ Error creating AI user: #{e.message}"
    nil
  end
end

# ============================================
# 2. CREATE USERS
# ============================================

# db/seeds.rb

def create_users
  puts "\n👤 Creating Users..."

  users_data = [
    {
      email: "alice@example.com",
      username: "alice_wonder",
      first_name: "Alice",
      last_name: "Wonder",
      password: "Password123!",
      admin: false,
      active: true,
      interests: [ "Technology", "AI", "Ethics" ],
      biography: "Passionate about AI ethics and future tech. I believe in evidence-based arguments and respectful discourse.",
      contribution_philosophy: "Seek truth through respectful debate. Every argument should be built on evidence and clarity."
    },
    {
      email: "bob@example.com",
      username: "bob_constructor",
      first_name: "Bob",
      last_name: "Builder",
      password: "Password123!",
      admin: false,
      active: true,
      interests: [ "Programming", "Software Architecture", "Web Development" ],
      biography: "Software engineer with 10 years of experience. Love debating about programming languages and architecture.",
      contribution_philosophy: "Code is law, but debate refines it. Best arguments come from practical experience."
    },
    {
      email: "carol@example.com",
      username: "carol_scientist",
      first_name: "Carol",
      last_name: "Scientist",
      password: "Password123!",
      admin: false,
      active: true,
      interests: [ "Science", "AI", "Research" ],
      biography: "PhD in Computer Science, focusing on AI and machine learning. Interested in the intersection of technology and society.",
      contribution_philosophy: "Evidence-based arguments only. Data speaks louder than opinions."
    },
    {
      email: "dave@example.com",
      username: "dave_moderator",
      first_name: "Dave",
      last_name: "Moderator",
      password: "Password123!",
      admin: true,
      active: true,
      interests: [ "Politics", "Philosophy", "Ethics" ],
      biography: "Platform moderator and debate enthusiast. Committed to maintaining respectful and constructive discussions.",
      contribution_philosophy: "Fair and balanced moderation. Every voice deserves to be heard."
    }
  ]

  users = []
  users_data.each do |data|
    begin
      user = User.find_or_create_by!(email: data[:email]) do |u|
        u.username = data[:username]
        u.first_name = data[:first_name]
        u.last_name = data[:last_name]
        u.password = data[:password]
        u.admin = data[:admin]
        u.active = data[:active]
        u.interests = data[:interests]
        u.biography = data[:biography]
        u.contribution_philosophy = data[:contribution_philosophy]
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
      puts "\n⚠️ Failed to create user: #{data[:email]} - #{e.message}"
      next
    end
  end

  puts "\n  ✅ Created #{users.count}/#{users_data.count} users"
  users
end

# ============================================
# 3. CREATE CATEGORIES
# ============================================

def create_categories
  puts "\n📂 Creating Categories..."

  categories_data = [
    { name: "Technology", slug: "technology", description: "Debates about technology and innovation." },
    { name: "Science", slug: "science", description: "Scientific discoveries and theories." },
    { name: "Politics", slug: "politics", description: "Political discourse and policy." },
    { name: "Philosophy", slug: "philosophy", description: "Deep philosophical questions." },
    { name: "AI & Ethics", slug: "ai-ethics", description: "Ethical implications of artificial intelligence." },
    { name: "Education", slug: "education", description: "Debates about education and learning." },
    { name: "Programming", slug: "programming", description: "Programming languages and practices." },
    { name: "Environment", slug: "environment", description: "Environmental and climate debates." }
  ]

  categories = []
  categories_data.each do |data|
    begin
      category = Category.find_or_create_by!(slug: data[:slug]) do |c|
        c.name = data[:name]
        c.description = data[:description]
      end
      categories << category
      print "."
    rescue => e
      puts "\n⚠️ Failed to create category: #{data[:name]} - #{e.message}"
      next
    end
  end

  puts "\n  ✅ Created #{categories.count}/#{categories_data.count} categories"
  categories
end

# ============================================
# 4. CREATE DEBATES
# ============================================

def create_debates(users, categories)
  puts "\n📝 Creating Debates..."

  return [] if users.empty? || categories.empty?

  alice, bob, carol, dave = users
  tech, science, politics, philosophy, ai_ethics, education, programming, environment = categories

  debates_data = [
    # ============================================
    # VERDICT DEBATES (No votes allowed)
    # ============================================
    {
      title: "Should AI replace software engineers?",
      description: "With the rise of AI coding assistants, will software engineers become obsolete?",
      category: tech,
      created_by: alice,
      phase: "verdict",
      starts_at: 30.days.ago,
      discussion_duration: 48,
      voting_duration: 72,
      tags: [ "AI", "Software Engineering", "Future of Work" ],
      verdict: "AI will augment software engineers, not replace them."
    },
    {
      title: "Should Ruby on Rails still be taught in 2026?",
      description: "Is Rails still relevant for modern web development education?",
      category: education,
      created_by: carol,
      phase: "verdict",
      starts_at: 25.days.ago,
      discussion_duration: 48,
      voting_duration: 72,
      tags: [ "Ruby on Rails", "Education", "Web Development" ],
      verdict: "Rails remains valuable for teaching MVC concepts."
    },
    {
      title: "Climate Change: Is it too late?",
      description: "Have we passed the tipping point for climate change reversal?",
      category: environment,
      created_by: dave,
      phase: "verdict",
      starts_at: 20.days.ago,
      discussion_duration: 48,
      voting_duration: 72,
      tags: [ "Climate", "Environment", "Sustainability" ],
      verdict: "While significant damage has been done, it's not too late."
    },

    # ============================================
    # VOTING DEBATES (Final votes allowed)
    # ============================================
    {
      title: "Future of AI in Scientific Discovery",
      description: "Can AI accelerate scientific breakthroughs in medicine, physics, and chemistry?",
      category: ai_ethics,
      created_by: bob,
      phase: "voting",
      starts_at: 5.days.ago,
      discussion_duration: 48,
      voting_duration: 72,
      tags: [ "AI", "Science", "Research" ],
      verdict: nil
    },
    {
      title: "Is Universal Basic Income the solution?",
      description: "Will universal basic income solve poverty and unemployment caused by automation?",
      category: politics,
      created_by: alice,
      phase: "voting",
      starts_at: 3.days.ago,
      discussion_duration: 48,
      voting_duration: 72,
      tags: [ "UBI", "Economics", "Automation" ],
      verdict: nil
    },

    # ============================================
    # DISCUSSION DEBATES (Discussion votes allowed)
    # ============================================
    {
      title: "The Impact of 5G Technology",
      description: "Will 5G technology revolutionize communication and IoT, or is it overhyped?",
      category: tech,
      created_by: bob,
      phase: "discussion",
      starts_at: 2.days.ago,
      discussion_duration: 48,
      voting_duration: 72,
      tags: [ "5G", "Technology", "IoT" ],
      verdict: nil
    },
    {
      title: "Should Web Development Be Taught in High School?",
      description: "Should web development become a standard part of high school curriculum?",
      category: education,
      created_by: carol,
      phase: "discussion",
      starts_at: 1.day.ago,
      discussion_duration: 48,
      voting_duration: 72,
      tags: [ "Education", "Web Development", "Curriculum" ],
      verdict: nil
    },
    {
      title: "AI vs Human Creativity",
      description: "Can AI truly be creative, or is it just pattern matching?",
      category: philosophy,
      created_by: carol,
      phase: "discussion",
      starts_at: 7.days.ago,
      discussion_duration: 48,
      voting_duration: 72,
      tags: [ "AI", "Creativity", "Philosophy" ],
      verdict: nil
    },

    # ============================================
    # UPCOMING DEBATES (No votes allowed)
    # ============================================
    {
      title: "Should Mars be colonized?",
      description: "Is colonizing Mars a necessary step for human survival or a waste of resources?",
      category: science,
      created_by: dave,
      phase: "upcoming",
      starts_at: 2.days.from_now,
      discussion_duration: 48,
      voting_duration: 72,
      tags: [ "Space", "Mars", "Colonization" ],
      verdict: nil
    },
    {
      title: "The Role of Open Source in Education",
      description: "How important is open source contribution for computer science students?",
      category: education,
      created_by: alice,
      phase: "upcoming",
      starts_at: 4.days.from_now,
      discussion_duration: 48,
      voting_duration: 72,
      tags: [ "Open Source", "Education", "Career" ],
      verdict: nil
    }
  ]

  debates = []
  debates_data.each do |data|
    begin
      debate = Debate.find_or_create_by!(title: data[:title]) do |d|
        d.description = data[:description]
        d.category = data[:category]
        d.created_by = data[:created_by]
        d.phase = data[:phase]
        d.starts_at = data[:starts_at]
        d.discussion_duration = data[:discussion_duration]
        d.voting_duration = data[:voting_duration]
        d.verdict = data[:verdict] if data[:verdict].present?
        d.tags = data[:tags]
      end
      debates << debate
      print "."
    rescue => e
      puts "\n⚠️ Failed to create debate: #{data[:title]} - #{e.message}"
      next
    end
  end

  puts "\n  ✅ Created #{debates.count}/#{debates_data.count} debates"
  debates
end

# ============================================
# 5. CREATE DEBATE PARTICIPANTS
# ============================================

def create_participants(users, debates)
  puts "\n👥 Creating Debate Participants..."

  return if users.empty? || debates.empty?

  alice, bob, carol, dave = users

  participants_data = [
    { user: alice, debates: debates[0..8] },
    { user: bob, debates: debates[0..8] },
    { user: carol, debates: debates[0..8] },
    { user: dave, debates: debates[0..8] }
  ]

  count = 0
  participants_data.each do |data|
    next if data[:debates].nil?
    data[:debates].each do |debate|
      begin
        DebateParticipant.find_or_create_by!(user: data[:user], debate: debate)
        count += 1
        print "."
      rescue => e
        puts "\n⚠️ Failed to create participant: #{data[:user].email} - #{debate.title} - #{e.message}"
        next
      end
    end
  end

  puts "\n  ✅ Created #{count} debate participants"
end

# ============================================
# 6. CREATE CLAIMS
# ============================================

def create_claims(users, debates)
  puts "\n💬 Creating Claims..."

  return if users.empty? || debates.empty?

  alice, bob, carol, dave = users

  claims_data = [
    # ============================================
    # Verdict Debate Claims (No votes)
    # ============================================
    {
      debate: debates[0],
      user: alice,
      stance: "pro",
      title: "AI will augment, not replace",
      body: "AI will handle repetitive tasks, allowing engineers to focus on higher-level problem solving."
    },
    {
      debate: debates[0],
      user: bob,
      stance: "con",
      title: "Massive job displacement inevitable",
      body: "Historically, automation has always displaced workers. AI coding will be no different."
    },
    {
      debate: debates[0],
      user: carol,
      stance: "pro",
      title: "New roles will emerge",
      body: "Just as calculators didn't eliminate mathematicians, AI won't eliminate engineers."
    },
    {
      debate: debates[1],
      user: carol,
      stance: "pro",
      title: "Rails is still the best for startups",
      body: "Rails' convention over configuration approach allows startups to ship products faster."
    },
    {
      debate: debates[1],
      user: alice,
      stance: "con",
      title: "JavaScript frameworks dominate",
      body: "The job market favors React and Node.js developers."
    },
    {
      debate: debates[2],
      user: dave,
      stance: "con",
      title: "It's too late to reverse damage",
      body: "We've already passed critical tipping points."
    },
    {
      debate: debates[2],
      user: carol,
      stance: "pro",
      title: "Technology can save us",
      body: "Carbon capture and renewable energy offer hope."
    },

    # ============================================
    # Voting Debate Claims (Final votes)
    # ============================================
    {
      debate: debates[3],
      user: bob,
      stance: "pro",
      title: "AI is revolutionizing drug discovery",
      body: "AI is already accelerating drug discovery by predicting molecular interactions."
    },
    {
      debate: debates[3],
      user: carol,
      stance: "pro",
      title: "Data analysis at unprecedented scale",
      body: "AI enables analysis of massive datasets that humans cannot process."
    },
    {
      debate: debates[3],
      user: alice,
      stance: "con",
      title: "Interpretability remains a challenge",
      body: "AI can find patterns but cannot explain why."
    },
    {
      debate: debates[4],
      user: alice,
      stance: "pro",
      title: "UBI will solve automation unemployment",
      body: "As automation eliminates jobs, UBI provides a safety net."
    },
    {
      debate: debates[4],
      user: bob,
      stance: "con",
      title: "UBI discourages work",
      body: "Universal income reduces motivation to work."
    },

    # ============================================
    # Discussion Debate Claims (Discussion votes)
    # ============================================
    {
      debate: debates[5],
      user: bob,
      stance: "pro",
      title: "5G will revolutionize IoT",
      body: "5G enables massive device connectivity and real-time data processing."
    },
    {
      debate: debates[5],
      user: alice,
      stance: "con",
      title: "5G is overhyped",
      body: "The benefits of 5G are marginal compared to 4G for most users."
    },
    {
      debate: debates[6],
      user: carol,
      stance: "pro",
      title: "Web dev should be taught in high school",
      body: "Digital skills are essential for the modern workforce."
    },
    {
      debate: debates[6],
      user: dave,
      stance: "con",
      title: "Core subjects should come first",
      body: "High school should focus on math, science, and language skills."
    },
    {
      debate: debates[7],
      user: carol,
      stance: "con",
      title: "AI cannot truly be creative",
      body: "AI systems are pattern-matching engines, not creative thinkers."
    },
    {
      debate: debates[7],
      user: bob,
      stance: "pro",
      title: "AI can generate novel ideas",
      body: "AI can explore solution spaces beyond human capabilities."
    },

    # ============================================
    # Upcoming Debate Claims (No votes)
    # ============================================
    {
      debate: debates[8],
      user: dave,
      stance: "pro",
      title: "Mars colonization is necessary",
      body: "Expanding to Mars ensures human survival and technological progress."
    },
    {
      debate: debates[8],
      user: alice,
      stance: "con",
      title: "Mars is a waste of resources",
      body: "We should focus on solving Earth's problems before leaving."
    },
    {
      debate: debates[9],
      user: alice,
      stance: "pro",
      title: "Open source is essential for education",
      body: "Open source teaches collaboration and real-world development skills."
    },
    {
      debate: debates[9],
      user: carol,
      stance: "con",
      title: "Open source is not for everyone",
      body: "Students need structured learning before contributing to open source."
    }
  ]

  claims = []
  claims_data.each do |data|
    begin
      claim = Claim.find_or_create_by!(
        debate: data[:debate],
        user: data[:user],
        title: data[:title]
      ) do |c|
        c.body = data[:body]
        c.stance = data[:stance]
      end
      claims << claim
      print "."
    rescue => e
      puts "\n⚠️ Failed to create claim: #{data[:title]} - #{e.message}"
      next
    end
  end

  puts "\n  ✅ Created #{claims.count}/#{claims_data.count} claims"
  claims
end

# ============================================
# 7. CREATE REPLIES
# ============================================

def create_replies(users, claims)
  puts "\n💬 Creating Replies..."

  return if users.empty? || claims.empty?

  alice, bob, carol, dave = users

  replies_data = [
    # Replies to Claim 1
    {
      claim: claims[0],
      user: bob,
      parent: nil,
      body: "I disagree. AI will eliminate more jobs than it creates. The transition will be painful.",
      stance: "con"
    },
    {
      claim: claims[0],
      user: carol,
      parent: nil,
      body: "Exactly! People said the same about electricity and computers. New industries will emerge.",
      stance: "pro"
    },
    {
      claim: claims[0],
      user: alice,
      parent: nil,
      body: "Both sides have valid points. The key is how we manage the transition.",
      stance: nil
    },

    # Replies to Claim 4
    {
      claim: claims[3],
      user: alice,
      parent: nil,
      body: "Rails is great for learning, but students need exposure to multiple frameworks.",
      stance: "con"
    },
    {
      claim: claims[3],
      user: dave,
      parent: nil,
      body: "I disagree. Rails provides a solid foundation that transfers to any framework.",
      stance: "pro"
    },

    # Replies to Claim 7
    {
      claim: claims[6],
      user: alice,
      parent: nil,
      body: "We need both prevention and adaptation. It's not either/or.",
      stance: "pro"
    }
  ]

  replies_data.each do |data|
    begin
      reply = Reply.find_or_create_by!(
        claim: data[:claim],
        user: data[:user],
        body: data[:body]
      ) do |r|
        r.stance = data[:stance]
        r.parent = data[:parent] if data[:parent].present?
      end
      print "."
    rescue => e
      puts "\n⚠️ Failed to create reply: #{data[:body][0..30]}... - #{e.message}"
      next
    end
  end

  puts "\n  ✅ Created replies"
end

# ============================================
# 8. CREATE VOTES
# ============================================

def create_votes(users, claims)
  puts "\n🗳️ Creating Votes..."

  return if users.empty? || claims.empty?

  alice, bob, carol, dave = users

  # Separate claims by debate phase
  discussion_claims = claims.select { |c| c.debate.discussion? }
  voting_claims = claims.select { |c| c.debate.voting? }

  # 1. Discussion Votes - Only for discussion phase
  if discussion_claims.any?
    puts "\n  📝 Discussion Votes (phase: discussion)"
    discussion_votes_data = []

    discussion_claims.each do |claim|
      [
        { user: alice, claim: claim, value: 1 },
        { user: bob, claim: claim, value: -1 },
        { user: carol, claim: claim, value: 1 },
        { user: dave, claim: claim, value: 1 }
      ].each do |vote_data|
        discussion_votes_data << vote_data
      end
    end

    discussion_votes_data.each do |data|
      begin
        DiscussionVote.find_or_create_by!(
          user: data[:user],
          claim: data[:claim]
        ) do |v|
          v.vote_value = data[:value]
        end
        print "."
      rescue => e
        puts "\n⚠️ Failed to create discussion vote: #{e.message}"
        next
      end
    end
  else
    puts "\n  ⚠️ No claims in discussion phase"
  end

  # 2. Final Votes - Only for voting phase
  if voting_claims.any?
    puts "\n  📝 Final Votes (phase: voting)"
    final_votes_data = []

    voting_claims.each do |claim|
      [
        { user: alice, claim: claim, score: 4 },
        { user: bob, claim: claim, score: 3 },
        { user: carol, claim: claim, score: 4 },
        { user: dave, claim: claim, score: 3 }
      ].each do |vote_data|
        final_votes_data << vote_data
      end
    end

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
        puts "\n⚠️ Failed to create final vote: #{e.message}"
        next
      end
    end
  else
    puts "\n  ⚠️ No claims in voting phase"
  end

  puts "\n  ✅ Discussion Votes: #{DiscussionVote.count}"
  puts "  ✅ Final Votes: #{FinalVote.count}"
end

# ============================================
# 9. CREATE MODERATION REPORTS
# ============================================

def create_moderation_reports(users, claims, replies)
  puts "\n📋 Creating Moderation Reports..."

  return if users.empty?

  alice, bob, carol, dave = users
  ai_user = User.ai_user

  # Build reports data with checks
  reports_data = []

  # Report 1
  if claims.any?
    reports_data << {
      reporter: alice,
      reported_user: bob,
      reportable: claims[0],
      reason: "personal_attack",
      details: "This user attacked me personally in their response.",
      status: "pending"
    }
  end

  # Report 2
  if replies.any?
    reports_data << {
      reporter: bob,
      reported_user: carol,
      reportable: replies[0],
      reason: "toxic_language",
      details: "Toxic language used in reply.",
      status: "ai_reviewed",
      ai_confidence_score: 0.92,
      ai_detected_reason: "Contains clear personal attack and hostile language.",
      ai_suggested_action: "warn"
    }
  end

  # Report 3
  if claims.count > 2
    reports_data << {
      reporter: carol,
      reported_user: dave,
      reportable: claims[2],
      reason: "misinformation",
      details: "Spreading misinformation about climate science.",
      status: "pending"
    }
  end

  # Report 4
  if replies.count > 1
    reports_data << {
      reporter: dave,
      reported_user: alice,
      reportable: replies[1],
      reason: "spam",
      details: "Promotional content with external links.",
      status: "resolved",
      action_taken: "delete_content",
      resolution_notes: "Content deleted due to spam violation.",
      resolved_at: 2.days.ago
    }
  end

  report_count = 0
  reports_data.each do |data|
    begin
      next if data[:reportable].nil?

      report = ModerationReport.find_or_initialize_by(
        reporter: data[:reporter],
        reportable: data[:reportable],
        reason: data[:reason]
      )

      report.assign_attributes(
        reported_user: data[:reported_user],
        details: data[:details],
        status: data[:status],
        ai_confidence_score: data[:ai_confidence_score],
        ai_detected_reason: data[:ai_detected_reason],
        ai_suggested_action: data[:ai_suggested_action],
        action_taken: data[:action_taken],
        resolution_notes: data[:resolution_notes],
        resolved_at: data[:resolved_at]
      )

      if ai_user && data[:status] == "resolved"
        report.moderator = ai_user
      end

      report.save!
      report_count += 1
      print "."
    rescue => e
      puts "\n⚠️ Failed to create moderation report: #{e.message}"
      next
    end
  end

  puts "\n  ✅ Created #{report_count} moderation reports"
end

# ============================================
# 10. CREATE USER ACTIVITIES
# ============================================

def create_user_activities(users, debates, claims, replies)
  puts "\n📊 Creating User Activities..."

  return if users.empty? || debates.empty?

  alice, bob, carol, dave = users

  # Build activities data with checks
  activities_data = []

  # Activity 1: Debate Created
  if debates.any?
    activities_data << {
      user: alice,
      activity_type: "debate_created",
      source: debates[0],
      title: debates[0].title,
      subtitle: "Created a new debate",
      metadata: { debate_id: debates[0].id, debate_title: debates[0].title },
      created_at: 30.days.ago
    }
  end

  # Activity 2: Claim Submitted
  if claims.any?
    activities_data << {
      user: bob,
      activity_type: "claim_submitted",
      source: claims[0],
      title: claims[0].title,
      subtitle: "Submitted a claim",
      metadata: { debate_id: claims[0].debate.id, debate_title: claims[0].debate.title },
      created_at: 29.days.ago
    }
  end

  # Activity 3: Reply
  if replies.any?
    activities_data << {
      user: alice,
      activity_type: "reply",
      source: replies[0],
      title: replies[0].claim.title,
      subtitle: "Replied to a claim",
      metadata: { claim_id: replies[0].claim.id, debate_id: replies[0].claim.debate.id },
      created_at: 28.days.ago
    }
  end

  # Activity 4: Vote Cast
  if FinalVote.any?
    activities_data << {
      user: carol,
      activity_type: "vote_cast",
      source: FinalVote.first,
      title: "Voted in debate",
      subtitle: "Cast a vote",
      metadata: { debate_id: FinalVote.first.claim.debate.id },
      created_at: 7.days.ago
    }
  end

  # Activity 5: Debate Won
  if debates.any?
    activities_data << {
      user: dave,
      activity_type: "debate_won",
      source: debates[0],
      title: debates[0].title,
      subtitle: "Won the debate",
      metadata: { debate_id: debates[0].id, debate_title: debates[0].title },
      created_at: 2.days.ago
    }
  end

  # Activity 6: Debate Joined
  if debates.count > 4
    activities_data << {
      user: alice,
      activity_type: "debate_joined",
      source: debates[4],
      title: debates[4].title,
      subtitle: "Joined debate",
      metadata: { debate_id: debates[4].id, debate_title: debates[4].title },
      created_at: 3.days.ago
    }
  end

  # Activity 7: Claim Won
  if claims.count > 1
    activities_data << {
      user: bob,
      activity_type: "claim_won",
      source: claims[1],
      title: claims[1].title,
      subtitle: "Winning claim",
      metadata: { debate_id: claims[1].debate.id, debate_title: claims[1].debate.title },
      created_at: 2.days.ago
    }
  end

  activity_count = 0
  activities_data.each do |data|
    begin
      next if data[:source].nil?

      UserActivity.find_or_create_by!(
        user: data[:user],
        activity_type: data[:activity_type],
        source: data[:source]
      ) do |ua|
        ua.title = data[:title]
        ua.subtitle = data[:subtitle]
        ua.metadata = data[:metadata]
        ua.created_at = data[:created_at]
        ua.updated_at = data[:created_at]
      end
      activity_count += 1
      print "."
    rescue => e
      puts "\n⚠️ Failed to create user activity: #{data[:title]} - #{e.message}"
      next
    end
  end

  puts "\n  ✅ Created #{activity_count} user activities"
end

# ============================================
# 11. CREATE NOTIFICATIONS
# ============================================

def create_notifications(users, debates, claims)
  puts "\n🔔 Creating Notifications..."

  return if users.empty? || debates.empty?

  alice, bob, carol, dave = users

  # Build notifications data with checks
  notifications_data = []

  # Notification 1: Pending Reply
  if debates.any?
    notifications_data << {
      user: bob,
      category: "pending_reply",
      notifiable: debates[0],
      triggered_by: debates[0].created_by,
      message: "You haven't replied to \"#{debates[0].title}\" yet",
      metadata: { debate_title: debates[0].title, phase: "discussion" }
    }
  end

  # Notification 2: Pending Vote
  if debates.count > 3
    notifications_data << {
      user: carol,
      category: "pending_vote",
      notifiable: debates[3],
      triggered_by: debates[3].created_by,
      message: "You haven't voted in \"#{debates[3].title}\" yet",
      metadata: { debate_title: debates[3].title, phase: "voting" }
    }
  end

  # Notification 3: Reply to Claim
  if claims.any?
    notifications_data << {
      user: alice,
      category: "reply",
      notifiable: claims[0],
      triggered_by: bob,
      message: "Bob replied to your claim",
      metadata: { claim_title: claims[0].title, debate_title: claims[0].debate.title }
    }
  end

  # Notification 4: Verdict Announcement
  if debates.any? && debates[0].verdict.present?
    notifications_data << {
      user: dave,
      category: "verdict_announcement",
      notifiable: debates[0],
      triggered_by: debates[0].created_by,
      message: "Verdict published for \"#{debates[0].title}\"",
      metadata: { debate_title: debates[0].title, verdict: debates[0].verdict }
    }
  end

  # Notification 5: Voting Phase Started
  if debates.count > 3
    notifications_data << {
      user: alice,
      category: "voting_phase",
      notifiable: debates[3],
      triggered_by: debates[3].created_by,
      message: "Voting phase has started for \"#{debates[3].title}\"",
      metadata: { debate_title: debates[3].title, phase: "voting" }
    }
  end

  # Notification 6: Debate Invitation
  if debates.count > 4
    notifications_data << {
      user: carol,
      category: "debate_invitation",
      notifiable: debates[4],
      triggered_by: debates[4].created_by,
      message: "Alice invited you to \"#{debates[4].title}\"",
      metadata: { debate_title: debates[4].title }
    }
  end

  notification_count = 0
  notifications_data.each do |data|
    begin
      next if data[:notifiable].nil?

      Notification.find_or_create_by!(
        user: data[:user],
        category: data[:category],
        notifiable: data[:notifiable]
      ) do |n|
        n.message = data[:message]
        n.triggered_by = data[:triggered_by]
        n.metadata = data[:metadata]
        n.read_at = nil
      end
      notification_count += 1
      print "."
    rescue => e
      puts "\n⚠️ Failed to create notification: #{data[:message]} - #{e.message}"
      next
    end
  end

  puts "\n  ✅ Created #{notification_count} notifications"
end

# ============================================
# 12. CREATE DEBATE TRANSITIONS
# ============================================

def create_debate_transitions(users, debates)
  puts "\n🔄 Creating Debate Transitions..."

  return if users.empty? || debates.empty?

  alice = users.first

  transitions_data = [
    {
      debate: debates[0],
      actor: alice,
      event_type: "new_debate",
      title: "New debate published",
      subtitle: debates[0].title,
      badge_label: "New",
      metadata: { phase: "upcoming", starts_at: debates[0].starts_at },
      created_at: 30.days.ago
    },
    {
      debate: debates[0],
      actor: alice,
      event_type: "discussion_started",
      title: "Discussion started",
      subtitle: debates[0].title,
      badge_label: "New",
      metadata: { phase: "discussion" },
      created_at: 28.days.ago
    },
    {
      debate: debates[0],
      actor: alice,
      event_type: "voting_opened",
      title: "Voting opened",
      subtitle: "Voting now open for \"#{debates[0].title}\"",
      badge_label: "Voting",
      metadata: { phase: "voting" },
      created_at: 4.days.ago
    },
    {
      debate: debates[0],
      actor: alice,
      event_type: "verdict_published",
      title: "Verdict published",
      subtitle: "Winner announced for \"#{debates[0].title}\"",
      badge_label: "Verdict",
      metadata: { phase: "verdict", winning_claim_title: "AI will augment, not replace" },
      created_at: 1.day.ago
    }
  ]

  transition_count = 0
  transitions_data.each do |data|
    begin
      DebateTransition.find_or_create_by!(
        debate: data[:debate],
        event_type: data[:event_type],
        title: data[:title]
      ) do |dt|
        dt.actor = data[:actor]
        dt.subtitle = data[:subtitle]
        dt.badge_label = data[:badge_label]
        dt.metadata = data[:metadata]
        dt.created_at = data[:created_at]
        dt.updated_at = data[:created_at]
      end
      transition_count += 1
      print "."
    rescue => e
      puts "\n⚠️ Failed to create debate transition: #{data[:title]} - #{e.message}"
      next
    end
  end

  puts "\n  ✅ Created #{transition_count} debate transitions"
end

# ============================================
# SEED EXECUTION
# ============================================

puts "\n🌱 Seeding database..."
puts "=" * 50

begin
  ai_user = create_ai_user
  users = create_users
  categories = create_categories

  if users.any? && categories.any?
    debates = create_debates(users, categories)
    create_participants(users, debates)
    claims = create_claims(users, debates)
    create_replies(users, claims)
    create_votes(users, claims)
    create_moderation_reports(users, claims, Reply.all)
    create_user_activities(users, debates, claims, Reply.all)
    create_notifications(users, debates, claims)
    create_debate_transitions(users, debates)
  else
    puts "\n Skipping dependent seeds: Users or Categories missing"
  end

rescue => e
  puts "\n❌ Fatal error during seeding: #{e.message}"
  puts e.backtrace.first(5)
end

# ============================================
# SUMMARY
# ============================================

puts "\n" + "=" * 50
puts "✅ SEED COMPLETE"
puts "=" * 50
puts "📊 Database Summary:"
puts "  Users:               #{User.count}"
puts "  Categories:          #{Category.count}"
puts "  Debates:             #{Debate.count}"
puts "  Claims:              #{Claim.count}"
puts "  Replies:             #{Reply.count}"
puts "  Discussion Votes:    #{DiscussionVote.count}"
puts "  Final Votes:         #{FinalVote.count}"
puts "  Moderation Reports:  #{ModerationReport.count}"
puts "  User Activities:     #{UserActivity.count}"
puts "  Notifications:       #{Notification.count}"
puts "  Debate Transitions:  #{DebateTransition.count}"
puts "=" * 50
puts "\n✅ Seeding completed successfully!"
