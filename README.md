# Debate Forum

## Description
A full-featured debate platform built with Ruby on Rails 8 where users can create debates, submit arguments, vote, and receive AI-generated verdict summaries. Features structured debate phases, threaded discussions, and an admin dashboard with AI-powered moderation.

## Features

### User Features
- Authentication with Devise (Login/Signup/Logout)
- Create and participate in structured debates
- Submit claims with Pro/Con stances
- Nested reply threads for deeper discussions
- Upvote/Downvote claims during discussion phase
- Final voting (score 1-4) during voting phase
- Public contributor profiles with stats
- Achievements and reputation system

### AI-Powered Features
- **AI Verdict Generation** - Local LLM (Ollama) analyzes all claims, replies, and votes to generate comprehensive debate verdict summaries
- **AI Moderation** - User reports are automatically analyzed with AI confidence scoring to prioritize and assist human moderators
- **AI Debate Generator** - Floating chat assistant creates complete debates with titles, descriptions, and suggested claims based on user input
- **AI Chat Assistant** - Context-aware floating chat for user help and guidance

### Admin Features
- Full CRUD for debates, categories, and users
- Moderation queue with AI-prioritized reports
- AI-assisted content moderation with confidence scores
- Admin dashboard with analytics
- User management (ban/suspend/warn)

### Technical Features
- Real-time updates with Turbo Streams
- Infinite scroll for debates list
- Premium dark theme with Tailwind CSS
- Search and filter debates (category, phase, tags)
- Mobile-responsive design
- Background jobs with Sidekiq
- Local LLM integration (Ollama)
- Cached user statistics

## Tech Stack

### Backend
- Ruby on Rails 8.1 - Web framework
- PostgreSQL - Database
- Redis - Caching and job queue
- Sidekiq - Background jobs
- Devise - Authentication
- FriendlyId - SEO-friendly slugs
- Kaminari - Pagination

### Frontend
- Hotwire Turbo - Real-time updates
- Stimulus - JavaScript controllers
- Tailwind CSS - Styling
- Heroicons - Icons

### AI and Integrations
- **Ollama** - Local LLM (Qwen2.5-Coder) for AI features
- **ActiveStorage** - File attachments

### Testing
- Minitest - Testing framework
- Fixtures - Test data

## AI Moderation System

### How AI Assists Moderation

The platform uses a local LLM (Ollama) to assist moderators in several ways:

1. **Automated Report Analysis**
   - Every user report is analyzed by AI
   - Confidence scores (0-1) indicate violation likelihood
   - Reports with high confidence (0.85+) are flagged for priority review
   - Suggested actions (delete, warn, suspend) are provided

2. **Moderation Workflow**
   ```
   User Reports Content
        ↓
   AI Analyzes Report
        ↓
   Confidence Score Generated
        ↓
   High Confidence → Priority Queue
   Low Confidence → Standard Queue
        ↓
   Moderator Reviews and Takes Action
   ```

3. **AI-Enhanced Decision Making**
   - Moderators see AI suggestions and confidence scores
   - AI provides context and reasoning for its assessment
   - Human moderators make final decisions
   - System learns from moderator actions

4. **Benefits**
   - Faster response to critical violations
   - Reduced moderator workload
   - Consistent initial assessment
   - Better prioritization of reports

### AI Models Used

| Feature | Model | Purpose |
|---------|-------|---------|
| Verdict Generation | Qwen2.5-Coder:3b | Analyze debates and generate summaries |
| Debate Generation | Qwen2.5-Coder:3b | Create debate content from user input |
| Moderation Analysis | Qwen2.5-Coder:3b | Analyze reports and suggest actions |
| Chat Assistant | Qwen2.5-Coder:3b | User help and guidance |

## Installation

### Prerequisites
```
Ruby 3.2+
PostgreSQL 14+
Redis 7+
Node.js 18+
Yarn 1.22+
Ollama (required for AI features)
```

### Setup

```bash
# Clone the repository
git clone https://github.com/yourusername/debate-forum.git
cd debate-forum

# Install dependencies
bundle install
yarn install

# Database setup
rails db:create
rails db:migrate
rails db:seed

# Environment variables
cp .env.example .env
# Edit .env with your configuration

# Start services
rails server                      # Rails app
bundle exec sidekiq                # Background jobs
redis-server                       # Redis (if not running)
ollama serve                       # Required: AI features
```

## AI Configuration

### Environment Variables

| Variable | Required | Default | Description |
|----------|----------|---------|-------------|
| `SECRET_KEY_BASE` | Yes | - | Rails secret key |
| `DATABASE_URL` | Yes | - | PostgreSQL connection |
| `REDIS_URL` | Yes | - | Redis connection |
| `OLLAMA_URL` | Yes | `http://localhost:11434` | Ollama endpoint |
| `OLLAMA_MODEL` | Yes | `qwen2.5-coder:3b` | AI model name |

### Pull AI Model

```bash
# Pull the default model
ollama pull qwen2.5-coder:3b

# Verify model is available
ollama list
```

## Usage

### User Flow
1. **Browse Debates** - View all debates with filters (category, phase, tags)
2. **View Debate** - Read claims, replies, and participate
3. **Submit Claim** - Add Pro/Con arguments during discussion phase
4. **Vote** - Upvote/downvote claims, cast final votes
5. **AI Verdict** - After voting, AI generates a verdict summary
6. **Profile** - View contributions, achievements, and stats

### Moderation Flow
1. **Report Content** - Users report inappropriate content
2. **AI Analysis** - System analyzes report with AI
3. **Priority Queue** - Reports sorted by AI confidence
4. **Moderator Review** - Moderator reviews with AI suggestions
5. **Action Taken** - Delete, warn, suspend, or dismiss
6. **Feedback Loop** - System learns from moderator decisions

### Admin Flow
1. **Dashboard** - Overview of platform activity
2. **Manage Debates** - Create, edit, delete debates
3. **Moderation Queue** - Review and resolve user reports
4. **User Management** - Ban, suspend, or warn users

## Database Schema

### Core Tables
| Table | Purpose |
|-------|---------|
| `users` | User accounts with roles and preferences |
| `categories` | Debate categories |
| `debates` | Debate topics with phases and timings |
| `claims` | Arguments (Pro/Con) |
| `replies` | Nested threaded replies |
| `discussion_votes` | Upvote/downvote values |
| `final_votes` | Score (1-4) during voting |

### Activity and Moderation
| Table | Purpose |
|-------|---------|
| `user_activities` | User action history |
| `debate_transitions` | Community feed events |
| `moderation_reports` | User reports with AI analysis |
| `notifications` | In-app notifications |
| `achievements` | User badges |

### AI Moderation Fields
| Field | Purpose |
|-------|---------|
| `ai_confidence_score` | AI confidence in violation (0-1) |
| `ai_detected_reason` | Reason AI detected violation |
| `ai_suggested_action` | AI suggested moderation action |
| `ai_confidence_action` | AI confidence in suggested action |

## AI Services

| Service | Purpose |
|---------|---------|
| `OllamaService` | Interfaces with local LLM |
| `DebateVerdictService` | Generates AI verdict summaries |
| `AnalyzeReportJob` | AI analysis of moderation reports |
| `GenerateVerdictJob` | Background job for verdict generation |
| `ChatController` | AI chat assistant for users |

## Testing

```bash
# Run all tests
rails test

# Run specific test
rails test test/controllers/debates_controller_test.rb

# Run with coverage
rails test --coverage
```

## Deployment

### Heroku

```bash
# Create Heroku app
heroku create your-app-name

# Add addons
heroku addons:create heroku-postgresql
heroku addons:create heroku-redis
heroku addons:create scheduler

# Deploy
git push heroku main

# Setup database
heroku run rails db:migrate
heroku run rails db:seed
```

## Project Structure

```
app/
├── controllers/        # Application controllers
│   ├── admin/          # Admin namespace
│   └── concerns/       # Shared controller concerns
├── models/             # Database models
├── views/              # View templates
├── services/           # Business logic services
├── jobs/               # Background jobs
├── javascript/         # Stimulus controllers
│   └── controllers/    # Stimulus controllers
└── assets/stylesheets/ # CSS with Tailwind

config/                 # Configuration files
db/                     # Migrations and seeds
test/                   # Minitest tests
```

## Key Services

| Service | Purpose |
|---------|---------|
| `UserActivityService` | Records user actions for activity feed |
| `DebateTransitionService` | Tracks debate lifecycle events |
| `UserStatsService` | Calculates and caches user statistics |
| `OllamaService` | Interfaces with local LLM |
| `TrendingTagsService` | Computes trending debate tags |
| `DebateVerdictService` | AI verdict generation |

## Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Write tests for your changes
4. Commit your changes (`git commit -m 'Add amazing feature'`)
5. Push to the branch (`git push origin feature/amazing-feature`)
6. Open a Pull Request

## License

MIT License - see [LICENSE](LICENSE) for details

## Acknowledgments

- [Ruby on Rails](https://rubyonrails.org/)
- [Hotwire](https://hotwired.dev/)
- [Tailwind CSS](https://tailwindcss.com/)
- [Ollama](https://ollama.ai/)
- [Sidekiq](https://sidekiq.org/)

---

**Built for thoughtful debate with AI-powered moderation**