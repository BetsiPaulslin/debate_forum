# TECHNICAL_DESIGN.md

# Debate Forum

**Technical Design Document**

---

# 1. Technology Stack

| Layer           | Technology                  |
| --------------- | --------------------------- |
| Framework       | Ruby on Rails 8             |
| Language        | Ruby 3.x                    |
| Database        | PostgreSQL                  |
| Authentication  | Devise                      |
| Authorization   | Pundit                      |
| CSS             | Tailwind CSS                |
| Frontend        | Hotwire (Turbo + Stimulus)  |
| Realtime        | Action Cable                |
| Background Jobs | Sidekiq                     |
| Queue           | Redis                       |
| Search          | PostgreSQL Full-Text Search |

---

# 2. Application Architecture

The application follows the standard Rails MVC architecture.

```text
                Browser
                    │
            Turbo Drive / Frames
                    │
                Rails Router
                    │
      ┌─────────────┴─────────────┐
      │                           │
 Controllers                  Action Cable
      │                           │
      ▼                           ▼
 Service Objects          Turbo Streams
      │
      ▼
 Active Record Models
      │
      ▼
 PostgreSQL
```

---

# 3. Folder Structure

```text
app/

├── controllers/
│   ├── home_controller.rb
│   ├── debates_controller.rb
│   ├── claims_controller.rb
│   ├── votes_controller.rb
│   ├── profiles_controller.rb
│   ├── profile_settings_controller.rb
│   └── admin/
│       └── debates_controller.rb
│
├── models/
│   ├── user.rb
│   ├── debate.rb
│   ├── claim.rb
│   ├── vote.rb
│   └── reputation.rb
│
├── views/
│   ├── home/
│   ├── debates/
│   ├── claims/
│   ├── profiles/
│   ├── profile_settings/
│   ├── admin/
│   └── layouts/
│
├── policies/
│   ├── debate_policy.rb
│   ├── claim_policy.rb
│   ├── vote_policy.rb
│   ├── profile_policy.rb
│   └── admin_policy.rb
│
├── jobs/
│   ├── debate_discussion_job.rb
│   ├── debate_voting_job.rb
│   ├── debate_verdict_job.rb
│   ├── debate_archive_job.rb
│   └── reputation_update_job.rb
│
├── channels/
│   └── debate_channel.rb
│
├── services/
│   ├── debate_scheduler.rb
│   ├── reputation_calculator.rb
│   └── debate_transitioner.rb
│
├── helpers/
│   ├── debates_helper.rb
│   ├── profiles_helper.rb
│   └── reputation_helper.rb
│
└── javascript/
    ├── controllers/
    └── channels/
```

---

# 4. Primary Models

```text
User
Debate
Claim
Vote
Reputation
```

---

# 5. Entity Relationship Diagram

```text
               User
             /  |  \
            /   |   \
           ▼    ▼    ▼
       Claim  Vote  Reputation
          │
          │
          ▼
       Debate
```

---

# 6. Active Record Associations

## User

```ruby
has_many :claims
has_many :votes
has_one :reputation, dependent: :destroy
has_many :winning_claims, class_name: 'Claim', foreign_key: 'winner_id'
```

---

## Debate

```ruby
has_many :claims, dependent: :destroy

enum status: {
  upcoming: 0,
  discussion: 1,
  voting: 2,
  verdict: 3,
  archived: 4
}
```

---

## Claim

```ruby
belongs_to :user
belongs_to :debate
has_many :votes, dependent: :destroy

scope :winning, -> { where(winner: true) }
scope :featured, -> { where(featured: true) }
```

---

## Vote

```ruby
belongs_to :user
belongs_to :claim

validates :user_id, uniqueness: { scope: :claim_id }
```

---

## Reputation

```ruby
belongs_to :user

# Attributes
# score: integer
# winning_arguments_count: integer
# community_favorites_count: integer
# accepted_rebuttals_count: integer
# moderator_highlights_count: integer
# total_debates_participated: integer
```

---

# 7. Debate Lifecycle

Every debate follows a predefined state machine.

```text
Upcoming

↓

Discussion

↓

Voting

↓

Verdict

↓

Archive
```

Suggested implementation:

```ruby
enum status: {
  upcoming: 0,
  discussion: 1,
  voting: 2,
  verdict: 3,
  archived: 4
}

# Timestamps for each phase
# discussion_started_at: datetime
# voting_started_at: datetime
# verdict_published_at: datetime
# archived_at: datetime
```

---

# 8. Routes

```text
/

Login / Sign Up

Debates

Debate Details

Claims

Votes

Contributor Profile

Profile Settings

Admin
```

Example:

```text
# Authentication routes (Devise)
GET    /users/sign_in                    # Login
GET    /users/sign_up                    # Sign Up
DELETE /users/sign_out                   # Logout

# Public routes
GET    /                                # Home (unauthenticated)
GET    /debates                         # Debates index
GET    /debates/:id                     # Debate show
POST   /debates/:id/claims              # Create claim
PATCH  /claims/:id                      # Update claim
DELETE /claims/:id                      # Delete claim
POST   /claims/:id/votes                # Cast vote
DELETE /claims/:id/votes                # Remove vote

# Authenticated routes
GET    /dashboard                       # Home (authenticated)

# Profile routes
GET    /profiles/:id                    # Contributor Profile
GET    /profile_settings                # Profile Settings
PATCH  /profile_settings                # Update profile settings

# Admin routes (scoped)
namespace :admin do
  resources :debates, except: [:show]
  resources :users, only: [:index, :edit, :update, :destroy]
  resources :claims, only: [:index, :destroy]
end
```

---

# 9. Controllers

```text
HomeController
DebatesController
ClaimsController
VotesController
ProfilesController
ProfileSettingsController
Admin::DebatesController
Admin::UsersController
Admin::ClaimsController
```

### Responsibilities

## HomeController

* Display unauthenticated homepage (public debate listing)
* Display authenticated dashboard (personalized workspace)
* Search debates
* Group debates by lifecycle status
* Authentication entry point

---

## DebatesController

* Show debate details
* Display timeline with current phase
* Render claims and voting interface

---

## ClaimsController

* Create claims during discussion phase
* Edit own claims
* Delete own claims
* Mark featured claims (admin only)

---

## VotesController

* Cast vote on claims during voting phase
* Prevent duplicate voting
* Update vote counts in real-time

---

## ProfilesController

* Display contributor portfolio
* Show debate history
* Display reputation summary
* Show winning arguments and recognitions
* List frequently debated topics
* Display contribution philosophy

---

## ProfileSettingsController

* Update profile photo
* Edit display name
* Edit biography
* Edit contribution philosophy
* Manage discussion interests
* Configure debate notification preferences
* Update email address
* Change password

---

## Admin::DebatesController

* Create debates
* Configure debate schedules
* Edit debate details
* Delete debates
* Force phase transitions (if needed)

---

## Admin::UsersController

* View user list
* Edit user roles
* Suspend/activate users
* View user contribution history

---

## Admin::ClaimsController

* Moderate inappropriate claims
* Delete claims
* Mark claims as featured
* Highlight moderator picks

---

# 10. Policies (Pundit)

```text
DebatePolicy
ClaimPolicy
VotePolicy
ProfilePolicy
AdminPolicy
```

### Rules

#### Users

* View all debates and profiles
* Submit claims during discussion phase
* Edit and delete own claims only
* Vote during voting phase
* View own and others' contributor profiles
* Edit own profile settings

#### Administrators

* Create, edit, and delete any debate
* Override phase transitions
* Delete any claim
* Moderate users (suspend/activate)
* Feature claims
* Highlight moderator picks
* Manage all user content

---

# 11. Hotwire

## Turbo Drive

Used for:
* Navigation between pages
* Fast page loads without full refresh

---

## Turbo Frames

Used for:
* Claim submission form
* Edit claim form
* Profile editing sections
* Settings panels
* Admin interface panels

---

## Turbo Streams

Broadcasts:
* New claim notification
* Vote count updates
* Debate phase changes
* Claim deletion
* Featured claims updates
* Profile updates

---

# 12. Action Cable

## Channel

```text
DebateChannel
```

### Broadcast Events

```text
claim_created        # New claim submitted
claim_updated        # Claim edited
claim_featured       # Claim featured by admin
vote_cast            # New vote cast
vote_removed         # Vote removed
status_changed       # Debate phase changed
winner_declared      # Winning argument announced
```

Users connected to a debate automatically receive real-time updates for all broadcast events.

---

# 13. Background Jobs

## Scheduled Jobs

```text
DebateDiscussionJob    # Opens discussion phase
DebateVotingJob        # Opens voting phase
DebateVerdictJob       # Publishes verdict
DebateArchiveJob       # Archives debate
ReputationUpdateJob    # Updates user reputation scores
```

## Execution Flow

```text
Admin Creates Debate
    ↓
Schedule Discussion
    ↓
Schedule Voting
    ↓
Schedule Verdict
    ↓
Archive Debate
    ↓
Update Reputation Scores
```

---

# 14. Reputation System

## Reputation Calculation

```ruby
class ReputationCalculator
  def calculate(user)
    score = 0
    score += user.claims.winning.count * 10
    score += user.claims.featured.count * 5
    score += user.votes.count * 1
    
    # Community recognition bonuses
    if user.claims.community_favorites.any?
      score += 3
    end
    
    score
  end
end
```

### Recognition Types

* **Winning Arguments**: Claim selected as debate winner (+10)
* **Community Favorites**: Claim with highest votes (+5)
* **Accepted Rebuttals**: Claim accepted as counter-argument (+3)
* **Moderator Highlights**: Claim featured by admin (+5)
* **Participation Bonus**: Active in multiple debates (+1 per debate)

### Reputation Update Frequency

* After each debate verdict is published
* After a claim receives moderator highlighting
* After vote counts reach specific thresholds

---

# 15. Search

## PostgreSQL Full-Text Search

### Searchable fields

* Debate title
* Debate description
* Claim content (for advanced search)

### Search page

```text
Home (Unauthenticated & Authenticated)
```

### Implementation

```ruby
class Debate < ApplicationRecord
  include PgSearch::Model
  
  pg_search_scope :search,
    against: [:title, :description],
    using: {
      tsearch: {
        prefix: true,
        dictionary: 'english'
      }
    }
end
```

---

# 16. Validations

## Debate

```ruby
validates :title, presence: true, uniqueness: true
validates :description, presence: true
validates :status, presence: true
validates :discussion_duration, presence: true, numericality: { greater_than: 0 }
validates :voting_duration, presence: true, numericality: { greater_than: 0 }
```

---

## Claim

```ruby
validates :body, presence: true, length: { minimum: 10 }
validates :user_id, uniqueness: { scope: :debate_id, message: "can only submit one claim per debate" }
validate :debate_must_be_in_discussion_phase
```

---

## Vote

```ruby
validates :user_id, uniqueness: { scope: :claim_id, message: "can only vote once per claim" }
validate :debate_must_be_in_voting_phase
```

---

## User (Devise defaults plus)

```ruby
validates :display_name, presence: true, length: { maximum: 50 }
validates :biography, length: { maximum: 500 }
validates :contribution_philosophy, length: { maximum: 300 }
```

---

# 17. Authorization Matrix

| Action                          | Guest | User | Admin |
| ------------------------------- | :---: | :--: | :---: |
| View debates                    |   ✓   |   ✓  |   ✓   |
| View debate details             |   ✓   |   ✓  |   ✓   |
| Search debates                  |   ✓   |   ✓  |   ✓   |
| View contributor profile        |   ✓   |   ✓  |   ✓   |
| Submit claim                    |   ✗   |   ✓  |   ✓   |
| Vote                            |   ✗   |   ✓  |   ✓   |
| Edit own claim                  |   ✗   |   ✓  |   ✓   |
| Delete own claim                |   ✗   |   ✓  |   ✓   |
| Edit own profile settings       |   ✗   |   ✓  |   ✓   |
| Manage notification preferences |   ✗   |   ✓  |   ✓   |
| Create debate                   |   ✗   |   ✗  |   ✓   |
| Edit debate                     |   ✗   |   ✗  |   ✓   |
| Delete debate                   |   ✗   |   ✗  |   ✓   |
| Moderate claims                 |   ✗   |   ✗  |   ✓   |
| Feature claims                  |   ✗   |   ✗  |   ✓   |
| Manage users                    |   ✗   |   ✗  |   ✓   |
| Force phase transitions         |   ✗   |   ✗  |   ✓   |
| Delete any claim                |   ✗   |   ✗  |   ✓   |

---

# 18. Page Responsibilities

## Home (Unauthenticated)

**Responsibilities:**
* Public landing page
* Search debates
* Grouped debate listing by lifecycle
* Platform discovery
* Authentication prompts

**Technologies:**
* PostgreSQL Full-Text Search
* Turbo Drive
* Tailwind CSS

---

## Home (Authenticated) / Dashboard

**Responsibilities:**
* Personalized user dashboard
* Two-column layout (65/35)
* Left column: My Workspace
  * Personalized greeting
  * User statistics
  * Continue Participating
  * My Recent Activity
* Right column: Community Activity
  * Notification-style feed
  * New debates
  * Phase transitions
  * Published verdicts
  * Trending debates
  * Upcoming debates
  * Community announcements

**Technologies:**
* Turbo Drive
* Tailwind CSS
* Stimulus for live feed updates

---

## Debate

**Responsibilities:**
* Display debate details
* Show claims and replies
* Voting interface
* Real-time updates for claims and votes
* Phase timeline
* Verdict display
* Winner announcement

**Technologies:**
* Turbo Frames
* Turbo Streams
* Action Cable (DebateChannel)
* Stimulus controllers for voting

---

## Login / Sign Up

**Responsibilities:**
* User authentication
* Registration
* Password reset
* Account confirmation

**Technologies:**
* Devise
* Tailwind CSS (dark theme, gold accents)
* Responsive split-screen layout (sign-up)

---

## Contributor Profile

**Responsibilities:**
* Display debate participation history
* Show reputation score and breakdown
* List winning arguments
* Display awards and recognition
* Show contribution philosophy
* Frequently debated topics summary
* Recent activity feed

**Technologies:**
* Turbo Drive
* Tailwind CSS
* Stimulus for sorting/filtering

---

## Profile Settings

**Responsibilities:**
* Update profile photo
* Edit display name and biography
* Edit contribution philosophy
* Manage discussion interests
* Configure debate notification preferences
* Update email address
* Change password
* Account deletion (with confirmation)

**Technologies:**
* Turbo Frames for sectioned editing
* Tailwind CSS
* Stimulus for form validation

---

## Admin

**Responsibilities:**
* Debate CRUD operations
* Phase scheduling
* Claim moderation
* User management
* Featured claims management
* System monitoring

**Technologies:**
* Pundit for authorization
* Sidekiq for scheduling
* Redis for job queuing
* Turbo Frames for admin interfaces

---

# 19. Background Processing Flow

```text
Admin creates debate with schedule
    ↓
Sidekiq schedules DebateDiscussionJob
    ↓
Discussion opens at scheduled time
    ↓
Sidekiq schedules DebateVotingJob
    ↓
Voting opens at scheduled time
    ↓
Sidekiq schedules DebateVerdictJob
    ↓
Verdict published
    ↓
Sidekiq schedules DebateArchiveJob
    ↓
Debate archived
    ↓
Sidekiq schedules ReputationUpdateJob
    ↓
User reputations recalculated
```

---

# 20. Real-Time Flow

## Claim Submission Flow

```text
User submits claim
    ↓
Claim saved to database
    ↓
Turbo Stream broadcasts claim_created event
    ↓
All connected users receive new claim
    ↓
Claim appears in debate view
    ↓
All users receive notification (optional)
```

## Vote Flow

```text
User votes on claim
    ↓
Vote saved to database
    ↓
Turbo Stream broadcasts vote_cast event
    ↓
Vote counter updates instantly for all viewers
    ↓
Claim order updates based on vote count
```

## Phase Transition Flow

```text
Background job triggers phase change
    ↓
Debate status updated in database
    ↓
Turbo Stream broadcasts status_changed event
    ↓
All connected users see updated phase
    ↓
Interface adapts (locking/unlocking features)
```

## Community Activity Feed

```text
Platform-wide event occurs
    ↓
Event saved to activity log
    ↓
Turbo Stream broadcasts to dashboard channel
    ↓
Authenticated users see feed updates
    ↓
Feed items appear in right column
```

---

# 21. Development Milestones

### Phase 1: Foundation

* Rails 8 setup
* PostgreSQL configuration
* Tailwind CSS installation
* Devise authentication
* Login and Sign Up pages (dark theme)

### Phase 2: Core Models

* User, Debate, Claim, Vote models
* Active Record associations
* Validations
* Database migrations

### Phase 3: Reputation System

* Reputation model
* Reputation calculation service
* Recognition types
* Profile display

### Phase 4: Basic Views

* Unauthenticated Home page
* Authenticated Dashboard (two-column layout)
* Debate page
* Contributor Profile page
* Profile Settings page
* Admin panel

### Phase 5: Authorization

* Pundit policies
* Role-based access control
* Admin middleware

### Phase 6: Hotwire Integration

* Turbo Frames for dynamic content
* Turbo Streams for broadcasts
* Stimulus controllers for interactivity

### Phase 7: Real-Time Features

* Action Cable setup
* Debate channel
* Real-time claim updates
* Live vote counting
* Community activity feed

### Phase 8: Background Jobs

* Sidekiq + Redis setup
* Debate phase transition jobs
* Reputation update jobs
* Scheduling logic

### Phase 9: Search

* PostgreSQL Full-Text Search
* Search interface
* Search results page

### Phase 10: Polish

* Responsive UI refinement
* Performance optimization
* Error handling
* Security review

### Phase 11: Testing & Deployment

* Unit and integration tests
* Deployment configuration
* Production monitoring setup

---

# 22. Database Schema (Key Tables)

## Users Table

```sql
users:
  id: integer
  email: string
  encrypted_password: string
  display_name: string
  biography: text
  contribution_philosophy: text
  profile_photo: string (URL)
  interests: text
  notification_preferences: jsonb
  reset_password_token: string
  remember_created_at: datetime
  created_at: datetime
  updated_at: datetime
```

## Debates Table

```sql
debates:
  id: integer
  title: string
  description: text
  status: integer (enum)
  discussion_duration: integer (hours)
  voting_duration: integer (hours)
  discussion_started_at: datetime
  voting_started_at: datetime
  verdict_published_at: datetime
  archived_at: datetime
  created_by: integer (user_id)
  created_at: datetime
  updated_at: datetime
```

## Claims Table

```sql
claims:
  id: integer
  body: text
  user_id: integer
  debate_id: integer
  featured: boolean (default: false)
  winner: boolean (default: false)
  community_favorite: boolean (default: false)
  moderator_highlight: boolean (default: false)
  votes_count: integer (default: 0)
  created_at: datetime
  updated_at: datetime
```

## Votes Table

```sql
votes:
  id: integer
  user_id: integer
  claim_id: integer
  created_at: datetime
  updated_at: datetime
```

## Reputations Table

```sql
reputations:
  id: integer
  user_id: integer
  score: integer (default: 0)
  winning_arguments_count: integer (default: 0)
  community_favorites_count: integer (default: 0)
  accepted_rebuttals_count: integer (default: 0)
  moderator_highlights_count: integer (default: 0)
  total_debates_participated: integer (default: 0)
  last_calculated_at: datetime
  created_at: datetime
  updated_at: datetime
```

## Activities Table

```sql
activities:
  id: integer
  user_id: integer (nullable)
  activity_type: string (enum)
  content: jsonb
  debate_id: integer (nullable)
  claim_id: integer (nullable)
  created_at: datetime
  updated_at: datetime
```

---

# 23. Design Principles

* Minimal navigation - five primary pages
* Purpose-driven features only
* Thin controllers
* Fat models where appropriate
* Reusable partials and components
* Service objects for business logic
* Background jobs for scheduled work
* Real-time UI using Hotwire
* Progressive enhancement
* Mobile-first responsive design
* Contributor-focused portfolio
* Minimal account settings
* Dark theme with gold accents
* Consistent design system throughout
* Clear separation between personal and community activity

---

# 24. Performance Considerations

## Caching Strategy

* Fragment caching for debate lists
* Counter caches for vote counts
* Eager loading for N+1 query prevention

## Database Indexes

```sql
-- For debate listing
CREATE INDEX index_debates_on_status ON debates(status);
CREATE INDEX index_debates_on_created_at ON debates(created_at);

-- For search
CREATE INDEX debates_search_idx ON debates USING GIN(to_tsvector('english', title || ' ' || description));

-- For claims filtering
CREATE INDEX index_claims_on_debate_id ON claims(debate_id);
CREATE INDEX index_claims_on_user_id ON claims(user_id);

-- For votes uniqueness
CREATE UNIQUE INDEX index_votes_on_user_id_and_claim_id ON votes(user_id, claim_id);

-- For activity feed
CREATE INDEX index_activities_on_created_at ON activities(created_at DESC);
```

## Optimizations

* Use counter caches for vote counts
* Paginate debate lists and activity feeds
* Use Active Job with Sidekiq for background processing
* Cache reputation calculations
* Optimize Turbo Stream broadcasts for large audiences
* Limit activity feed to recent events (e.g., last 7 days)

---

# 25. Security Considerations

## Authentication

* Devise with secure password hashing (bcrypt)
* HTTPS enforcement in production
* Session timeout configuration
* Account lockout after failed attempts

## Authorization

* Pundit policies for all resource access
* Admin namespace with separate authentication
* CSRF protection enabled

## Data Protection

* Input sanitization
* Parameter filtering for sensitive data
* Rate limiting for public endpoints
* SQL injection prevention via ActiveRecord

## User Data

* Email confirmation for registration
* Password strength validation
* Account lockout after failed attempts

---

# 26. Future Enhancements (Out of Scope)

* Nested discussion threads and replies
* Debate categories and tags
* File attachments for arguments
* Email notifications
* Analytics dashboard
* Advanced search filters
* API endpoints
* Mobile application
* Debate templates
* Export debate transcripts

These enhancements are intentionally excluded to keep the project aligned with its educational objective of demonstrating core Rails 8 concepts with a focused, maintainable architecture.

---

# 27. Deployment Considerations

## Environment Variables

```text
DATABASE_URL
REDIS_URL
SMTP_HOST
SMTP_USERNAME
SMTP_PASSWORD
RAILS_MASTER_KEY
SECRET_KEY_BASE
ADMIN_EMAILS (comma-separated)
```

## Production Services

* **Hosting**: Platform like Heroku, Render, or AWS
* **Database**: PostgreSQL managed service
* **Redis**: Managed Redis for Sidekiq and Action Cable
* **Background Jobs**: Sidekiq with Redis
* **Asset Hosting**: Cloud CDN for static assets

## Monitoring

* Application performance monitoring (APM)
* Error tracking (e.g., Sentry)
* Log aggregation
* Uptime monitoring

---

# 28. Testing Strategy

## Unit Tests

* Model validations and associations
* Service object logic
* Reputation calculation methods
* Policy authorization rules

## Integration Tests

* Controller actions
* API endpoints
* Background job execution
* Real-time broadcast functionality

## System Tests

* User journeys
* Debate lifecycle transitions
* Authentication flows
* Admin workflows
* Dashboard personalization

## Test Framework

* Minitest (Rails default) or RSpec
* FactoryBot for test data
* Capybara for system tests
* Database cleaner for test isolation
