# Thedal: AI-Powered Interactive College Finder

Thedal is a React Single Page Application built to help students search, compare, and locate engineering and arts & science colleges across Tamil Nadu. It combines an interactive Google Map, student profiles, favorites, search history, and an AI counseling chatbot (**Thiravi**) powered by Google Gemini, backed by **PostgreSQL**.

---

## Technical Stack

- **Frontend:** React 19, React Router v7, Zustand, Tailwind CSS, Framer Motion
- **Backend API:** Node.js HTTP API (`server/index.mjs`) + Vercel Serverless adapter (`api/index.mjs`)
- **Database & Auth:** PostgreSQL (salted `scrypt` password hashing, hashed sessions, Google ID token verification)
- **AI & Maps:** Google Gemini API (`@google/generative-ai`), Google Maps, OpenStreetMap Nominatim

---

## Database Setup (PostgreSQL)

1. Create a PostgreSQL database named `ai_college_finder` (or use a cloud PostgreSQL connection string via `DATABASE_URL`).
2. Run [postgres_setup.sql](postgres_setup.sql) to create all tables, indexes, triggers, and seed 542 Tamil Nadu colleges and locations:
   ```bash
   psql -U postgres -d ai_college_finder -f postgres_setup.sql
   ```

### Main Tables
- `users` & `sessions`: Authentication accounts and active sessions
- `colleges` & `college_locations`: Institutions and map coordinates
- `courses` & `college_courses`: Academic catalog
- `student_profiles`, `student_education`, `student_preferences`: Student profile & preferences
- `favorite_colleges`, `search_history`, `college_views`, `student_activities`: Student activity
- `admin_profiles` & `developer_profiles`: Admin access and developer info

---

## Environment Configuration

Copy `.env.example` to `.env` and fill in your values:

```env
# Local PostgreSQL
PGHOST=localhost
PGPORT=5432
PGDATABASE=ai_college_finder
PGUSER=postgres
PGPASSWORD=your_postgres_password_here
API_PORT=4000

# Or Cloud PostgreSQL (for Vercel / production)
# DATABASE_URL=postgresql://user:password@host/dbname?sslmode=require

# Google & AI Services
VITE_GOOGLE_MAPS_API_KEY=your_google_maps_api_key_here
VITE_GEMINI_API_KEY=your_gemini_api_key_here
VITE_GOOGLE_CLIENT_ID=your_google_client_id_here
```

---

## Local Commands

```bash
npm install     # Install dependencies
npm start       # Start PostgreSQL API server + Vite dev server together
npm run server  # Start only the PostgreSQL API server (port 4000)
npm run dev     # Start only the Vite frontend (port 5173)
npm run build   # TypeScript check + production build
npm run lint    # Run Oxlint checks
```

---

## Deploying to Vercel

1. Set **`DATABASE_URL`** (your cloud PostgreSQL connection string) plus `VITE_GOOGLE_CLIENT_ID`, `VITE_GOOGLE_MAPS_API_KEY`, and `VITE_GEMINI_API_KEY` in Vercel Environment Variables.
2. Run `postgres_setup.sql` once against that cloud PostgreSQL database.
3. Deploy `main` — `vercel.json` routes `/api/*` to the PostgreSQL serverless API (`api/index.mjs`) and everything else to the React app.
