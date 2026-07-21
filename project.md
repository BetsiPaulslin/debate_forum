# Debate Forum

*A structured platform for scheduled discussions, argument submission, voting, and verdicts.*

---

## Project Overview

Debate Forum is a modern web application that enables users to participate in structured debates. Rather than functioning as a traditional discussion forum, the platform guides each debate through a defined lifecycle where participants submit arguments, vote on claims, and view the final verdict.

The application is intentionally minimal. Every page and feature exists to serve a specific purpose while demonstrating modern Ruby on Rails development practices.

---

## Project Objectives

The primary objectives of Debate Forum are to:

- Provide a structured debate experience.
- Encourage organized discussions through defined debate phases.
- Allow participants to submit and vote on arguments.
- Display real-time updates without requiring page refreshes.
- Automate debate progression from creation to archive.
- Maintain a clean, responsive, and intuitive user interface.
- Encourage contributors to build reputation through thoughtful participation.
- Organize debates by categories for easy discovery and navigation.
- Enable users to filter and browse debates by topic interest.

---

## Debate Lifecycle

Every debate follows the same lifecycle:

```
Upcoming → Open Discussion → Voting → Verdict → Archive
```

### Phase Descriptions

| Phase | Description |
|-------|-------------|
| Upcoming | Debate is scheduled but not yet open. Users can only view details. |
| Open Discussion | Participants submit claims and replies. |
| Voting | Discussion is locked and users vote on submitted claims. |
| Verdict | Winning arguments are displayed. |
| Archive | Debate becomes read-only for future reference. |

---

## Application Structure

The application intentionally contains only **seven primary pages**.

```
                    Debate Forum
                        │
                Login / Sign Up
                        │
                        ▼
                Home (Unauthenticated)
                        │
              (User Authentication)
                        │
                        ▼
                Home (Authenticated)
                        │
              ┌─────────┴─────────┐
              │                   │
         Debate Page      Contributor Profile
              │                   │
              └─────────┬─────────┘
                        │
                (Admin Authorized Only)
                        │
              ┌─────────┴─────────┐
              │                   │
         Admin Panel     Categories
```

---

## Page 1 – Login / Sign Up

### Purpose
The authentication pages provide secure access to the platform for registered users.

### Design
- Premium dark minimalist design matching the application theme.
- Responsive split-screen layout for the Sign Up page.
- Consistent design system: Tailwind CSS, dark theme, gold accents, Inter typography.

### Features
- User registration
- Secure login
- Password reset
- Account confirmation

---

## Page 2 – Home (Unauthenticated)

### Purpose
The unauthenticated homepage serves as a public landing page for visitors to explore the platform and discover debates.

### Features
- Browse debates grouped by lifecycle
- Filter debates by category
- Search debates
- View category index with debate counts
- View debate summaries with category badges
- Prompt to register or log in
- Platform overview

### Sections
```
--------------------------------------------------------

Debate Forum

[All Categories ▼]  Search...  [Login] [Sign Up]

--------------------------------------------------------

Categories

• Technology (12 debates)
• Politics (8 debates)
• Science (6 debates)
• Health (4 debates)
• Business (3 debates)
• Education (3 debates)
• Lifestyle (2 debates)

--------------------------------------------------------

Upcoming

• Debate A  [Technology]  📅 Starts: Dec 15
• Debate B  [Politics]    📅 Starts: Dec 18

--------------------------------------------------------

Open Discussion

• Debate C  [Science]  💬 24 claims
• Debate D  [Health]   💬 18 claims

--------------------------------------------------------

Voting

• Debate E  [Business]  🗳️ 42 votes

--------------------------------------------------------

Archive

• Debate F  [Technology]  🏆 Verdict: Pro wins
• Debate G  [Politics]    🏆 Verdict: Con wins

--------------------------------------------------------
```

---

## Page 3 – Home (Authenticated)

### Purpose
The authenticated homepage is a personalized dashboard for logged-in users.

### Layout
Two-column layout (approximately 65/35) separating personal activity from community activity.

### Left Column – My Workspace
- Personalized greeting
- User statistics (debates participated, claims submitted, reputation score)
- Continue Participating (active debates the user is involved in)
- My Recent Activity (personal debate participation history)
- My Preferred Categories (categories the user frequently engages with)

### Right Column – Community Activity
- Compact notification-style feed showing platform-wide events:
  - New debates created
  - Debates entering voting phase
  - Published verdicts
  - Trending debates
  - Upcoming debates
  - Community announcements
  - Popular categories this week

---

## Page 4 – Debate

### Purpose
The Debate page is where all user interaction takes place. Participants remain on this page throughout the discussion and voting process.

### Features
- Debate information
- Category badge
- Debate timeline
- Current debate phase
- Submit claims
- View claims
- Vote on claims
- Live activity updates
- Final verdict

### Wireframe
```
--------------------------------------------------------

Debate Topic  [Category: Technology]

Upcoming → Discussion → Voting → Verdict → Archive

Current Phase: Discussion

--------------------------------------------------------

Claims

▲ 18
Claim A

[Reply]

-----------------------------

▲ 12
Claim B

[Reply]

--------------------------------------------------------

Submit Claim

Title

Body

[Submit]

--------------------------------------------------------

Live Activity

• New claim submitted
• Vote updated
• Debate entered Voting

--------------------------------------------------------
```

---

## Page 5 – Contributor Profile

### Purpose
The Contributor Profile page serves as a debate portfolio, showcasing a user's participation history and intellectual contributions.

This is not a social profile. It exists to demonstrate credibility through debate engagement.

### Features
- Debate history
- Debates by category participation
- Featured arguments
- Winning arguments
- Awards and recognition
- Reputation summary
- Frequently debated topics
- Contribution philosophy
- Recent debate activity

---

## Page 6 – Administration

### Purpose
The Administration page provides tools for managing debates. Only authorized administrators can access this page.

### Features
- Create debates
- Assign categories to debates
- Schedule debate phases
- Edit debates
- Delete debates
- Moderate claims
- Manage users

### Wireframe
```
--------------------------------------------------------

Create Debate

Title: [________________________]

Category: [Technology ▼]

Start Time: [________]

Discussion Duration: [________]

Voting Duration: [________]

[Create Debate]

--------------------------------------------------------

Scheduled Debates

Title              Category      Status
Debate A           Technology    Upcoming     [Edit] [Delete]
Debate B           Politics      Discussion   [Edit] [Delete]
Debate C           Science       Voting       [Edit] [Delete]

--------------------------------------------------------

Moderation

Reported Claims: [View All]

Suspend User: [________________] [Suspend]

--------------------------------------------------------
```

---

## Page 7 – Categories

### Purpose
The Categories page provides an overview of all debate categories, allowing users to browse debates by topic.

### Features
- List all categories with descriptions
- Debate count per category
- Recent debates in each category
- Category-specific debate feeds
- Follow categories (optional)

### Wireframe
```
--------------------------------------------------------

Categories

Browse debates by topic

--------------------------------------------------------

🔬 Technology (12 debates)

Description: Latest in tech, gadgets, and digital innovation

Recent Debates:
• AI Ethics Debate (Open Discussion)
• Future of Remote Work (Upcoming)

[Browse All]

--------------------------------------------------------

🏛️ Politics (8 debates)

Description: Political discourse, policy, and governance

Recent Debates:
• Universal Basic Income (Voting)
• Climate Policy (Archive)

[Browse All]

--------------------------------------------------------

🧪 Science (6 debates)

Description: Scientific discoveries and research

Recent Debates:
• Gene Editing Ethics (Open Discussion)

[Browse All]

--------------------------------------------------------
```

---

## Page 8 – Profile Settings

### Purpose
The Profile Settings page allows contributors to manage their public profile, account information, and debate-related notification preferences.

Unlike the Contributor Profile, which serves as a public portfolio of debate participation, the Profile Settings page is private and enables users to customize how they present themselves on the platform.

### Features
- Update profile photo
- Edit display name
- Edit biography
- Edit contribution philosophy
- Manage discussion interests
- Select preferred categories
- Filter debates by categories
- Configure debate notification preferences
- Update email address
- Change password

---

## User Journey

```
Login / Sign Up
    ↓
Browse Debates (Unauthenticated Home)
    ↓
Filter by Category
    ↓
Authenticate
    ↓
Personalized Dashboard (Authenticated Home)
    ↓
Open Debate
    ↓
Submit Claim
    ↓
Vote
    ↓
View Verdict
    ↓
Archived Debate
    ↓
View Contributor Profile
    ↓
Manage Profile Settings
```

---

## Core Features

### Authentication
Users register and sign in before participating in debates. The authentication experience includes premium Login and Sign Up pages designed with a dark minimalist theme, gold accents, and responsive split-screen layout for sign-up.

### Categories
Debates are organized into categories to help users discover discussions that interest them.

#### Category Management
- Categories are created by administrators
- Each debate belongs to one category
- Categories have unique names and slugs for URL-friendly routing
- Categories display debate counts
- Categories can be filtered and browsed

#### Category Features
- Category index page showing all categories with descriptions and debate counts
- Category-specific debate feeds
- Category badges displayed on debate cards and pages
- Category filtering on the home page
- Category preferences in user profiles

### Contributor Reputation
Users build credibility through meaningful debate participation rather than platform activity.

Reputation is earned by:
- Submitting well-reasoned claims that receive votes
- Having claims selected as winning arguments in verdicts
- Consistent participation across multiple debates
- Constructive engagement during discussion phases

Reputation is not earned through:
- Logging in daily
- Posting frequently
- Accumulating followers
- Any form of gamification or engagement metrics

Recognition may include:
- Winning Arguments
- Community Favorites
- Accepted Rebuttals
- Moderator Highlights
- Category Expert (frequent participation in a specific category)

These recognitions are displayed on contributor portfolios and reflect the quality of a participant's contributions rather than platform activity.

### Debate Participation
Participants can:
- View debates
- Browse debates by category
- Submit claims during discussion
- Read other arguments
- Vote during the voting phase

### Real-Time Updates
The interface updates automatically whenever:
- A new claim is submitted
- Votes change
- Debate phases transition

Users never need to manually refresh the page.

### Automated Scheduling
Debates automatically transition between phases based on their configured schedule. No administrator intervention is required after scheduling.

### Search
Users can search debates by title, description, or category from the Home page.

### Personalized Dashboard
Authenticated users see a two-column dashboard with:
- **My Workspace**: Personalized greeting, statistics, active debates, and recent activity.
- **Community Activity**: Notification-style feed of platform-wide events.

This separates personal participation from community awareness, keeping users informed without overwhelming them.

---

## Design Principles

The application follows a minimalist design philosophy.

- Seven primary pages
- Simple navigation
- Clear typography
- Responsive interface
- Purpose-driven features
- No unnecessary menus
- No feature duplication
- Contributor-focused portfolio
- Minimal account settings
- Dark theme with gold accents
- Consistent design system throughout

---

## Product Vision

Debate Forum aims to reward intellectual contribution and build long-term credibility through thoughtful debate rather than engagement metrics.

The platform values quality of argument over quantity of participation, encouraging users to develop a reputation based on the merit of their contributions.

---

## Features Excluded

The following features are intentionally excluded to keep the application focused:

- Messaging
- Followers
- Friend system
- Trending debates
- Emoji reactions
- Social feeds
- Analytics dashboards
- Complex notification center
- XP or leveling systems
- Login streaks
- Coins or virtual currency
- Global leaderboards
- Connected social accounts
- Public activity feeds
- Complex privacy settings
- Extensive account management features

These features are outside the project's scope and do not contribute to its primary objectives.

---

## Functional Requirements

### Users
Users can:
- Register and log in
- Browse debates (unauthenticated)
- Filter debates by category
- Access personalized dashboard (authenticated)
- Search debates
- Submit claims
- Vote during voting
- View verdicts
- Read archived debates
- View contributor profiles
- Build reputation through debate participation
- Earn recognition for winning arguments
- Manage their public contributor profile
- Update biography and contribution philosophy
- Manage discussion interests
- Select preferred categories
- Configure debate notification preferences
- Update account information
- Change password

### Administrators
Administrators can:
- Create debates
- Assign categories to debates
- Create, edit, and delete categories
- Configure schedules
- Edit debates
- Remove debates
- Moderate inappropriate claims
- Manage users

---

## Technical Features

The application demonstrates the following technologies:

| Technology | Purpose |
|------------|---------|
| Ruby on Rails 8 | Core framework |
| Active Record | Database relationships |
| Devise | User authentication |
| Pundit | Authorization |
| Turbo Drive | Fast page navigation |
| Turbo Frames | Partial page updates |
| Turbo Streams | Live UI updates |
| Action Cable | Real-time communication |
| Sidekiq | Background jobs |
| Redis | Job queue management |
| PostgreSQL Full-Text Search | Debate search |
| Tailwind CSS | Responsive styling |
