# Thedal: AI-Powered Interactive College Finder

Thedal is a state-of-the-art Single Page React Application engineered to help students search, compare, and filter educational institutions across Tamil Nadu. It integrates an interactive map locator, dynamic user profile mapping, and an intelligent AI counseling chatbot powered by Gemini Flash API, backed by a production-ready Supabase database layer.

---

## Technical Stack

- **Frontend**: React 19, React Router v7, Zustand, Tailwind CSS, Framer Motion
- **Database & Authentication**: Supabase (PostgreSQL with RLS policy guards)
- **AI Services**: Google Gemini API SDK (`@google/generative-ai`)
- **Geocoding & Maps**: OpenStreetMap Nominatim API, React Google Maps
- **Linting & Code Quality**: Oxlint

---

## Architecture Overview

```
User (Browser View)
  │
  ├──► UI Pages (Home, Dashboard, Compare, Profile, Admin)
  │      │
  │      └──► State Management (Zustand: store.ts)
  │             │
  │             ├──► Supabase Client Auth & Database CRUD Operations
  │             ├──► Gemini Generative AI (Chatbot & College Insights)
  │             └──► OpenStreetMap Nominatim (Dynamic Geocoding)
```

---

## Database Schema Design

Thedal's schema utilizes relational PostgreSQL tables with primary key UUID generators, foreign key cascades, auto-updating timestamps, and B-tree indexes:

- **`colleges`**: Stores institution details, codes, affiliations, ownership type, established year, and credentials.
- **`college_locations`**: Stores geocoded latitude and longitude coordinates associated with each college.
- **`courses`**: Catalogue of academic degrees and levels.
- **`college_courses`**: Relational junction table mapping intakes, fees, and eligibility requirements per college.
- **`student_profiles`**: Personal profile settings mapped directly to Supabase Auth (`auth.users`).
- **`favorite_colleges`**: Shortlisted college bookmarks per student.
- **`search_history` & `college_views`**: Logs student telemetry for personalized recommendations.
- **`admin_profiles`**: Identifies authorized admin users.

---

## Setup & Environment Configuration

Copy `.env.example` to `.env` in the root directory and configure the variables:

```ini
# Supabase Backend Configuration
VITE_SUPABASE_URL=https://<your-project-id>.supabase.co
VITE_SUPABASE_ANON_KEY=<your-anonymous-key>

# AI Integration Keys
VITE_GEMINI_API_KEY=<your-gemini-api-key>

# Map Provider API
VITE_GOOGLE_MAPS_API_KEY=<your-google-maps-api-key>
```

### Seeding Database

To initialize and populate the database with the pre-seeded catalog of 295 institutions and locations:
1. Open the Supabase SQL editor.
2. Load and run the contents of [supabase_setup.sql](file:///c:/Users/BALA SUBBRAMANIAN I/OneDrive/Desktop/event/supabase_setup.sql).

---

## Security Model

1. **Row-Level Security (RLS)**: Public tables (`colleges`, `college_locations`) enforce RLS policies restricting unauthorized database mutation. Only queries satisfying `is_active = true` are selected by default.
2. **Cryptographic Router Guards**: App router wrappers dynamically query the Supabase session token to verify user and admin roles. Fallback mockup sessions are disabled when an active backend endpoint is configured.

---

## Local Development Commands

```bash
# Install package dependencies
npm install

# Start local Vite development server
npm run dev

# Run Oxlint compiler code quality checks
npm run lint

# Build optimized production bundle
npm run build
```
