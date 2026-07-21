# Create AI system user
ai_user = User.find_or_create_by!(email: "ai@debate-forum.com") do |u|
  u.username = "ai_moderator"
  u.first_name = "AI"
  u.last_name = "Moderator"
  u.password = SecureRandom.hex(32)
  u.admin = true
  u.system_user = true
  u.active = true
end

puts "✅ AI User created: #{ai_user.id}"
