# AI College Finder – Complete PostgreSQL Database Setup

## 1. Project Overview

This database is designed for an **AI College Finder** website.

The website has two main users:

1. **Students**
   - Sign up / login
   - Maintain their profile
   - Search colleges
   - View college details
   - View college location
   - Save/favorite colleges
   - Track activities such as searches and viewed colleges

2. **Admin**
   - Add and update college information
   - Add college location information
   - Manage college data
   - View student/user activity when required

The database uses **PostgreSQL**.

> Recommended authentication architecture:
> Use **Supabase Auth** for signup/login/password/OTP authentication and use PostgreSQL tables for application profile data. Do NOT store plain-text passwords in your own `students` table.

---

# 2. Main Database Modules

The database is divided into these modules:

```text
Authentication
    |
    +-- Supabase Auth
    |
Student Profile
    |
    +-- Student Details
    +-- Student Education
    +-- Student Preferences
    |
College Data
    |
    +-- Colleges
    +-- College Locations
    +-- Courses
    +-- College Courses
    |
Student Activities
    |
    +-- Favorite Colleges
    +-- Search History
    +-- Viewed Colleges
```

---

# 3. Database Relationship

```text
auth.users
    |
    | 1 : 1
    v
student_profiles
    |
    +--------------------+
    |                    |
    v                    v
student_preferences   student_education

colleges
    |
    +--------------------+
    |                    |
    v                    v
college_locations     college_courses
                         |
                         v
                      courses

student_profiles
    |
    +--------------------+
    |                    |
    v                    v
favorite_colleges    search_history

student_profiles
    |
    v
college_views
    |
    v
colleges
```

---

# 4. Database Name

For a normal PostgreSQL installation:

```sql
CREATE DATABASE ai_college_finder;
```

Then connect to the database:

```sql
\c ai_college_finder;
```

If using Supabase, the database is already created. Run the SQL scripts inside the Supabase SQL Editor.

---

# 5. Required Extensions

```sql
CREATE EXTENSION IF NOT EXISTS pgcrypto;
```

This is useful for UUID generation.

---

# 6. College Tables

## 6.1 Colleges Table

This is the main table containing college information.

```sql
CREATE TABLE colleges (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    college_code VARCHAR(50) UNIQUE,

    college_name VARCHAR(255) NOT NULL,

    college_type VARCHAR(50),
    ownership_type VARCHAR(50),

    university_name VARCHAR(255),

    description TEXT,

    established_year INTEGER,

    accreditation TEXT,

    affiliation TEXT,

    website_url TEXT,

    phone VARCHAR(30),

    email VARCHAR(255),

    address TEXT,

    city VARCHAR(100),

    district VARCHAR(100),

    state VARCHAR(100) DEFAULT 'Tamil Nadu',

    country VARCHAR(100) DEFAULT 'India',

    pincode VARCHAR(10),

    logo_url TEXT,

    image_url TEXT,

    is_active BOOLEAN DEFAULT TRUE,

    created_at TIMESTAMPTZ DEFAULT NOW(),

    updated_at TIMESTAMPTZ DEFAULT NOW()
);
```

---

# 7. College Location Table

Location information should be stored separately so the website can use maps and distance-based searching.

```sql
CREATE TABLE college_locations (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    college_id UUID NOT NULL UNIQUE
        REFERENCES colleges(id)
        ON DELETE CASCADE,

    latitude DECIMAL(10, 7) NOT NULL,

    longitude DECIMAL(10, 7) NOT NULL,

    landmark TEXT,

    map_url TEXT,

    google_place_id TEXT,

    verified BOOLEAN DEFAULT FALSE,

    created_at TIMESTAMPTZ DEFAULT NOW(),

    updated_at TIMESTAMPTZ DEFAULT NOW()
);
```

### Example

```text
College:
Ramakrishna Engineering College

Latitude:
11.0168

Longitude:
76.9558

Landmark:
Near XYZ Bus Stand

Google Place ID:
xxxxxxxx
```

---

# 8. Courses Table

A separate courses table avoids repeating the same course name for every college.

```sql
CREATE TABLE courses (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    course_name VARCHAR(255) NOT NULL,

    course_level VARCHAR(100),

    course_type VARCHAR(100),

    description TEXT,

    created_at TIMESTAMPTZ DEFAULT NOW(),

    UNIQUE(course_name, course_level)
);
```

Examples:

```text
B.Sc Computer Science
BCA
B.E Computer Science and Engineering
B.Tech Information Technology
B.Com
BBA
MBA
MCA
M.Sc Computer Science
```

---

# 9. College Courses Table

This table connects colleges and courses.

```sql
CREATE TABLE college_courses (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    college_id UUID NOT NULL
        REFERENCES colleges(id)
        ON DELETE CASCADE,

    course_id UUID NOT NULL
        REFERENCES courses(id)
        ON DELETE CASCADE,

    duration_years DECIMAL(3,1),

    annual_fee DECIMAL(12,2),

    total_fee DECIMAL(12,2),

    intake INTEGER,

    eligibility TEXT,

    admission_process TEXT,

    entrance_exam TEXT,

    is_active BOOLEAN DEFAULT TRUE,

    created_at TIMESTAMPTZ DEFAULT NOW(),

    UNIQUE(college_id, course_id)
);
```

---

# 10. Student Profile

Authentication should be handled by Supabase Auth.

The user's authentication ID is stored in `user_id`.

```sql
CREATE TABLE student_profiles (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    user_id UUID NOT NULL UNIQUE
        REFERENCES auth.users(id)
        ON DELETE CASCADE,

    first_name VARCHAR(100) NOT NULL,

    last_name VARCHAR(100),

    phone VARCHAR(20),

    date_of_birth DATE,

    gender VARCHAR(30),

    profile_image_url TEXT,

    city VARCHAR(100),

    district VARCHAR(100),

    state VARCHAR(100),

    pincode VARCHAR(10),

    current_education VARCHAR(255),

    education_level VARCHAR(100),

    preferred_state VARCHAR(100),

    preferred_city VARCHAR(100),

    bio TEXT,

    created_at TIMESTAMPTZ DEFAULT NOW(),

    updated_at TIMESTAMPTZ DEFAULT NOW()
);
```

---

# 11. Student Education Table

If students need to save multiple education records:

```sql
CREATE TABLE student_education (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    student_id UUID NOT NULL
        REFERENCES student_profiles(id)
        ON DELETE CASCADE,

    institution_name VARCHAR(255),

    education_level VARCHAR(100),

    course_name VARCHAR(255),

    board_or_university VARCHAR(255),

    passing_year INTEGER,

    percentage DECIMAL(5,2),

    cgpa DECIMAL(4,2),

    created_at TIMESTAMPTZ DEFAULT NOW()
);
```

Example:

```text
Student
    |
    +-- 10th
    +-- 12th
    +-- Diploma
    +-- UG
```

---

# 12. Student Preferences

This table stores what the student is looking for.

```sql
CREATE TABLE student_preferences (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    student_id UUID NOT NULL UNIQUE
        REFERENCES student_profiles(id)
        ON DELETE CASCADE,

    preferred_course VARCHAR(255),

    preferred_course_level VARCHAR(100),

    preferred_district VARCHAR(100),

    preferred_city VARCHAR(100),

    preferred_college_type VARCHAR(100),

    preferred_ownership VARCHAR(100),

    max_annual_fee DECIMAL(12,2),

    hostel_required BOOLEAN DEFAULT FALSE,

    transport_required BOOLEAN DEFAULT FALSE,

    created_at TIMESTAMPTZ DEFAULT NOW(),

    updated_at TIMESTAMPTZ DEFAULT NOW()
);
```

---

# 13. Favorite Colleges

Students can save colleges.

```sql
CREATE TABLE favorite_colleges (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    student_id UUID NOT NULL
        REFERENCES student_profiles(id)
        ON DELETE CASCADE,

    college_id UUID NOT NULL
        REFERENCES colleges(id)
        ON DELETE CASCADE,

    created_at TIMESTAMPTZ DEFAULT NOW(),

    UNIQUE(student_id, college_id)
);
```

This allows:

```text
Student
    |
    +-- Favorite College 1
    +-- Favorite College 2
    +-- Favorite College 3
```

---

# 14. College Search History

Store what students search for.

```sql
CREATE TABLE search_history (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    student_id UUID
        REFERENCES student_profiles(id)
        ON DELETE CASCADE,

    search_query TEXT,

    searched_course VARCHAR(255),

    searched_city VARCHAR(100),

    searched_district VARCHAR(100),

    searched_state VARCHAR(100),

    created_at TIMESTAMPTZ DEFAULT NOW()
);
```

---

# 15. College View History

This stores colleges viewed by students.

```sql
CREATE TABLE college_views (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    student_id UUID
        REFERENCES student_profiles(id)
        ON DELETE CASCADE,

    college_id UUID NOT NULL
        REFERENCES colleges(id)
        ON DELETE CASCADE,

    viewed_at TIMESTAMPTZ DEFAULT NOW()
);
```

---

# 16. Student Activity Table

For a general activity log:

```sql
CREATE TABLE student_activities (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    student_id UUID
        REFERENCES student_profiles(id)
        ON DELETE CASCADE,

    activity_type VARCHAR(100) NOT NULL,

    activity_data JSONB,

    created_at TIMESTAMPTZ DEFAULT NOW()
);
```

Example activity types:

```text
LOGIN
PROFILE_UPDATED
COLLEGE_SEARCH
COLLEGE_VIEWED
COLLEGE_FAVORITED
COLLEGE_UNFAVORITED
COURSE_SEARCH
```

---

# 17. Admin Profile

If the website has admin users:

```sql
CREATE TABLE admin_profiles (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    user_id UUID NOT NULL UNIQUE
        REFERENCES auth.users(id)
        ON DELETE CASCADE,

    full_name VARCHAR(200) NOT NULL,

    role VARCHAR(50) DEFAULT 'admin',

    is_active BOOLEAN DEFAULT TRUE,

    created_at TIMESTAMPTZ DEFAULT NOW()
);
```

---

# 18. Updated At Trigger

Automatically update `updated_at`.

```sql
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;
```

Apply it:

```sql
CREATE TRIGGER update_colleges_updated_at
BEFORE UPDATE ON colleges
FOR EACH ROW
EXECUTE FUNCTION update_updated_at_column();
```

```sql
CREATE TRIGGER update_student_profiles_updated_at
BEFORE UPDATE ON student_profiles
FOR EACH ROW
EXECUTE FUNCTION update_updated_at_column();
```

```sql
CREATE TRIGGER update_student_preferences_updated_at
BEFORE UPDATE ON student_preferences
FOR EACH ROW
EXECUTE FUNCTION update_updated_at_column();
```

```sql
CREATE TRIGGER update_college_locations_updated_at
BEFORE UPDATE ON college_locations
FOR EACH ROW
EXECUTE FUNCTION update_updated_at_column();
```

---

# 19. Important Indexes

Indexes make college searching faster.

```sql
CREATE INDEX idx_colleges_name
ON colleges(college_name);

CREATE INDEX idx_colleges_city
ON colleges(city);

CREATE INDEX idx_colleges_district
ON colleges(district);

CREATE INDEX idx_colleges_state
ON colleges(state);

CREATE INDEX idx_college_courses_college
ON college_courses(college_id);

CREATE INDEX idx_college_courses_course
ON college_courses(course_id);

CREATE INDEX idx_student_profiles_user
ON student_profiles(user_id);

CREATE INDEX idx_favorite_colleges_student
ON favorite_colleges(student_id);

CREATE INDEX idx_search_history_student
ON search_history(student_id);

CREATE INDEX idx_college_views_student
ON college_views(student_id);
```

---

# 20. College Search Query

Search by college name:

```sql
SELECT
    c.id,
    c.college_name,
    c.city,
    c.district,
    c.state,
    c.website_url
FROM colleges c
WHERE c.college_name ILIKE '%engineering%'
AND c.is_active = TRUE
ORDER BY c.college_name;
```

---

# 21. Search College by District

```sql
SELECT
    c.college_name,
    c.city,
    c.district,
    c.state
FROM colleges c
WHERE c.district ILIKE '%Madurai%'
AND c.is_active = TRUE;
```

---

# 22. Search College by Course

```sql
SELECT
    c.college_name,
    c.city,
    co.course_name,
    cco.annual_fee
FROM colleges c
JOIN college_courses cco
    ON c.id = cco.college_id
JOIN courses co
    ON co.id = cco.course_id
WHERE co.course_name ILIKE '%Computer Science%'
AND c.is_active = TRUE;
```

---

# 23. Search by Course and District

```sql
SELECT
    c.college_name,
    c.city,
    c.district,
    co.course_name,
    cco.annual_fee
FROM colleges c
JOIN college_courses cco
    ON c.id = cco.college_id
JOIN courses co
    ON co.id = cco.course_id
WHERE co.course_name ILIKE '%Computer Science%'
AND c.district ILIKE '%Madurai%'
AND c.is_active = TRUE;
```

---

# 24. College Details Page Query

When a student clicks a college:

```sql
SELECT
    c.*,
    cl.latitude,
    cl.longitude,
    cl.landmark,
    cl.map_url,
    cl.google_place_id
FROM colleges c
LEFT JOIN college_locations cl
    ON c.id = cl.college_id
WHERE c.id = 'COLLEGE_UUID';
```

---

# 25. Student Profile Query

```sql
SELECT
    sp.*,
    u.email
FROM student_profiles sp
JOIN auth.users u
    ON u.id = sp.user_id
WHERE sp.user_id = 'USER_UUID';
```

---

# 26. Student Favorites

```sql
SELECT
    c.id,
    c.college_name,
    c.city,
    c.district,
    fc.created_at AS saved_at
FROM favorite_colleges fc
JOIN colleges c
    ON c.id = fc.college_id
WHERE fc.student_id = 'STUDENT_UUID'
ORDER BY fc.created_at DESC;
```

---

# 27. Add College

```sql
INSERT INTO colleges (
    college_code,
    college_name,
    college_type,
    ownership_type,
    university_name,
    description,
    website_url,
    address,
    city,
    district,
    state,
    country,
    pincode
)
VALUES (
    'COL001',
    'Example Engineering College',
    'Engineering',
    'Private',
    'Example University',
    'Engineering college description',
    'https://example.com',
    'Example College Road',
    'Madurai',
    'Madurai',
    'Tamil Nadu',
    'India',
    '625001'
)
RETURNING id;
```

Save the returned `id`.

---

# 28. Add College Location

Use the college ID returned above.

```sql
INSERT INTO college_locations (
    college_id,
    latitude,
    longitude,
    landmark,
    map_url,
    google_place_id,
    verified
)
VALUES (
    'COLLEGE_UUID',
    9.9252,
    78.1198,
    'Near Main Bus Stand',
    'https://maps.google.com/',
    'GOOGLE_PLACE_ID',
    TRUE
);
```

---

# 29. Add Course

```sql
INSERT INTO courses (
    course_name,
    course_level,
    course_type
)
VALUES (
    'B.Sc Computer Science',
    'UG',
    'Science'
)
RETURNING id;
```

---

# 30. Connect Course with College

```sql
INSERT INTO college_courses (
    college_id,
    course_id,
    duration_years,
    annual_fee,
    total_fee,
    intake,
    eligibility,
    admission_process
)
VALUES (
    'COLLEGE_UUID',
    'COURSE_UUID',
    3,
    50000,
    150000,
    60,
    '12th pass',
    'Merit based admission'
);
```

---

# 31. Student Signup Flow

Recommended flow:

```text
Student
   |
   v
Signup Page
   |
   v
Supabase Auth
   |
   +---- Email/Password
   |
   +---- Email OTP if enabled
   |
   v
Authentication successful
   |
   v
Create student_profiles row
   |
   v
Student Dashboard
```

The authentication password should remain inside the authentication system.

Do NOT create:

```text
password
password_hash
plain_password
```

inside `student_profiles`.

---

# 32. Student Login Flow

```text
Student enters email/password
            |
            v
       Supabase Auth
            |
       Authentication
         successful?
        /          \
      No            Yes
      |              |
 Show error       Dashboard
                     |
                     v
             Load student profile
```

---

# 33. Create Student Profile After Signup

Example:

```sql
INSERT INTO student_profiles (
    user_id,
    first_name,
    last_name,
    phone,
    current_education,
    education_level,
    city,
    district,
    state
)
VALUES (
    'AUTH_USER_UUID',
    'Bala',
    'Subbramanian',
    '9999999999',
    'B.Sc Computer Science',
    'UG',
    'Madurai',
    'Madurai',
    'Tamil Nadu'
);
```

---

# 34. Save Student Favorite

```sql
INSERT INTO favorite_colleges (
    student_id,
    college_id
)
VALUES (
    'STUDENT_UUID',
    'COLLEGE_UUID'
)
ON CONFLICT (student_id, college_id)
DO NOTHING;
```

---

# 35. Remove Favorite

```sql
DELETE FROM favorite_colleges
WHERE student_id = 'STUDENT_UUID'
AND college_id = 'COLLEGE_UUID';
```

---

# 36. Record College View

```sql
INSERT INTO college_views (
    student_id,
    college_id
)
VALUES (
    'STUDENT_UUID',
    'COLLEGE_UUID'
);
```

---

# 37. Record Search

```sql
INSERT INTO search_history (
    student_id,
    search_query,
    searched_course,
    searched_city,
    searched_district,
    searched_state
)
VALUES (
    'STUDENT_UUID',
    'Computer Science colleges',
    'B.Sc Computer Science',
    'Madurai',
    'Madurai',
    'Tamil Nadu'
);
```

---

# 38. Row Level Security

If using Supabase, enable RLS.

```sql
ALTER TABLE student_profiles ENABLE ROW LEVEL SECURITY;

ALTER TABLE student_education ENABLE ROW LEVEL SECURITY;

ALTER TABLE student_preferences ENABLE ROW LEVEL SECURITY;

ALTER TABLE favorite_colleges ENABLE ROW LEVEL SECURITY;

ALTER TABLE search_history ENABLE ROW LEVEL SECURITY;

ALTER TABLE college_views ENABLE ROW LEVEL SECURITY;

ALTER TABLE student_activities ENABLE ROW LEVEL SECURITY;
```

---

# 39. Student Profile Security Policies

Students can view their own profile:

```sql
CREATE POLICY "Students can view own profile"
ON student_profiles
FOR SELECT
USING (auth.uid() = user_id);
```

Students can create their own profile:

```sql
CREATE POLICY "Students can create own profile"
ON student_profiles
FOR INSERT
WITH CHECK (auth.uid() = user_id);
```

Students can update their own profile:

```sql
CREATE POLICY "Students can update own profile"
ON student_profiles
FOR UPDATE
USING (auth.uid() = user_id)
WITH CHECK (auth.uid() = user_id);
```

---

# 40. Favorite College Security

```sql
CREATE POLICY "Students can view own favorites"
ON favorite_colleges
FOR SELECT
USING (
    student_id IN (
        SELECT id
        FROM student_profiles
        WHERE user_id = auth.uid()
    )
);
```

```sql
CREATE POLICY "Students can add own favorites"
ON favorite_colleges
FOR INSERT
WITH CHECK (
    student_id IN (
        SELECT id
        FROM student_profiles
        WHERE user_id = auth.uid()
    )
);
```

```sql
CREATE POLICY "Students can delete own favorites"
ON favorite_colleges
FOR DELETE
USING (
    student_id IN (
        SELECT id
        FROM student_profiles
        WHERE user_id = auth.uid()
    )
);
```

---

# 41. Public College Search

If your website allows visitors/students to search colleges before logging in, you can make college data publicly readable.

```sql
ALTER TABLE colleges ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Anyone can view active colleges"
ON colleges
FOR SELECT
USING (is_active = TRUE);
```

For locations:

```sql
ALTER TABLE college_locations ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Anyone can view college locations"
ON college_locations
FOR SELECT
USING (TRUE);
```

For courses:

```sql
ALTER TABLE courses ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Anyone can view courses"
ON courses
FOR SELECT
USING (TRUE);
```

For college courses:

```sql
ALTER TABLE college_courses ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Anyone can view active college courses"
ON college_courses
FOR SELECT
USING (is_active = TRUE);
```

---

# 42. Admin Security

College INSERT/UPDATE/DELETE operations should NOT be available to normal students.

Recommended architecture:

```text
Student
   |
   +-- SELECT college data
   +-- SELECT own profile
   +-- UPDATE own profile
   +-- INSERT favorite
   +-- DELETE favorite

Admin
   |
   +-- INSERT college
   +-- UPDATE college
   +-- DELETE/deactivate college
   +-- INSERT location
   +-- UPDATE location
   +-- INSERT courses
   +-- UPDATE courses
```

Use a secure backend/admin role for administrative operations.

Never expose a database service-role key in frontend JavaScript.

---

# 43. Suggested Frontend Pages

```text
/
├── Home
├── Login
├── Signup
├── Verify OTP
├── Dashboard
├── Profile
├── Edit Profile
├── College Search
├── College Details
├── Compare Colleges
├── Favorite Colleges
├── Search History
└── Admin
    ├── Dashboard
    ├── Add College
    ├── Edit College
    ├── Manage Locations
    ├── Manage Courses
    └── Manage Students
```

---

# 44. Suggested Backend Structure

If using React + Supabase:

```text
React Frontend
      |
      v
Supabase Auth
      |
      v
Supabase PostgreSQL
      |
      +-- student_profiles
      +-- student_education
      +-- student_preferences
      +-- colleges
      +-- college_locations
      +-- courses
      +-- college_courses
      +-- favorite_colleges
      +-- search_history
      +-- college_views
      +-- student_activities
```

---

# 45. Environment Variables

Frontend should contain only safe public configuration such as:

```env
VITE_SUPABASE_URL=YOUR_SUPABASE_PROJECT_URL
VITE_SUPABASE_ANON_KEY=YOUR_SUPABASE_ANON_KEY
```

Do NOT put:

```env
SUPABASE_SERVICE_ROLE_KEY
DATABASE_PASSWORD
POSTGRES_PASSWORD
```

inside frontend code or commit them to GitHub.

For server-side code, keep secret credentials only in server/environment configuration.

---

# 46. Recommended Folder Structure

```text
ai-college-finder/
│
├── src/
│   ├── components/
│   ├── pages/
│   │   ├── Login.jsx
│   │   ├── Signup.jsx
│   │   ├── Dashboard.jsx
│   │   ├── Profile.jsx
│   │   ├── Colleges.jsx
│   │   ├── CollegeDetails.jsx
│   │   └── Favorites.jsx
│   │
│   ├── services/
│   │   ├── supabase.js
│   │   ├── authService.js
│   │   ├── collegeService.js
│   │   └── profileService.js
│   │
│   ├── hooks/
│   ├── routes/
│   └── App.jsx
│
├── database/
│   ├── 01_extensions.sql
│   ├── 02_tables.sql
│   ├── 03_indexes.sql
│   ├── 04_triggers.sql
│   ├── 05_rls.sql
│   └── 06_seed_data.sql
│
├── .env
├── .gitignore
└── README.md
```

---

# 47. Recommended Database Build Order

Run the database setup in this order:

```text
1. Create PostgreSQL/Supabase project
        ↓
2. Enable pgcrypto
        ↓
3. Create colleges
        ↓
4. Create college_locations
        ↓
5. Create courses
        ↓
6. Create college_courses
        ↓
7. Create student_profiles
        ↓
8. Create student_education
        ↓
9. Create student_preferences
        ↓
10. Create favorite_colleges
        ↓
11. Create search_history
        ↓
12. Create college_views
        ↓
13. Create student_activities
        ↓
14. Create admin_profiles
        ↓
15. Create indexes
        ↓
16. Create updated_at triggers
        ↓
17. Enable RLS
        ↓
18. Create RLS policies
        ↓
19. Insert college data
        ↓
20. Test signup/login
        ↓
21. Test college search
        ↓
22. Test profile
        ↓
23. Test favorites
```

---

# 48. Minimum Data You Should Store for Each College

```text
College ID
College Code
College Name
College Type
Ownership Type
University
Description
Established Year
Accreditation
Affiliation
Website
Phone
Email
Address
City
District
State
Country
Pincode
Logo
Image

Location:
Latitude
Longitude
Landmark
Google Place ID
Google Maps URL
Verified

Courses:
Course Name
Course Level
Duration
Annual Fee
Total Fee
Intake
Eligibility
Admission Process
Entrance Exam
```

---

# 49. Minimum Student Information

```text
Authentication:
Email
Password handled by Supabase Auth
Email/OTP verification

Profile:
First Name
Last Name
Phone
Date of Birth
Gender
Profile Image
City
District
State
Pincode
Current Education
Education Level
Bio

Preferences:
Preferred Course
Preferred Course Level
Preferred City
Preferred District
Preferred State
Maximum Fee
Hostel Required
Transport Required
```

---

# 50. AI College Finder Integration

The AI layer should use database information rather than inventing college information.

Example:

```text
Student asks:
"Madurai-la B.Sc Computer Science colleges sollu"

        ↓

AI application

        ↓

Database search

        ↓

colleges
    +
college_courses
    +
college_locations

        ↓

Verified database results

        ↓

AI formats the result for the student
```

The AI should preferably return college IDs from the database so that the frontend can open the correct College Details page.

---

# 51. Example AI Search Logic

Student:

```text
I want B.Sc Computer Science colleges in Madurai.
```

Application extracts:

```text
course = B.Sc Computer Science
district = Madurai
```

Then SQL:

```sql
SELECT
    c.id,
    c.college_name,
    c.city,
    c.district,
    c.address,
    c.website_url,
    cl.latitude,
    cl.longitude
FROM colleges c
JOIN college_courses cc
    ON c.id = cc.college_id
JOIN courses co
    ON cc.course_id = co.id
LEFT JOIN college_locations cl
    ON c.id = cl.college_id
WHERE co.course_name ILIKE '%B.Sc Computer Science%'
AND c.district ILIKE '%Madurai%'
AND c.is_active = TRUE
AND cc.is_active = TRUE;
```

---

# 52. Future Tables

You can add these later without changing the basic architecture:

```text
college_reviews
college_ratings
college_facilities
college_hostels
college_transport
college_cutoffs
college_placements
college_events
college_gallery
college_documents
student_applications
student_notifications
chat_history
ai_recommendations
college_comparisons
```

---

# 53. Recommended Final Architecture

```text
                    AI COLLEGE FINDER
                           |
            +--------------+--------------+
            |                             |
        Frontend                       Backend
      React / Next.js             Server / Supabase
            |                             |
            +--------------+--------------+
                           |
                    Supabase Auth
                           |
                    PostgreSQL
                           |
        +------------------+-------------------+
        |                  |                   |
     Students           Colleges            Activity
        |                  |                   |
        |                  |                   |
 student_profiles       colleges          search_history
 student_education     locations          college_views
 preferences            courses            favorites
                        college_courses     activities
```

---

# 54. Important Security Rules

```text
1. Never store plain-text passwords.
2. Use Supabase Auth for authentication.
3. Enable Row Level Security.
4. Students should access only their own private profile data.
5. Students can read active college data.
6. Students must not directly modify college master data.
7. Admin operations should be protected.
8. Never expose service-role keys in frontend code.
9. Never commit database passwords to GitHub.
10. Validate all user input.
11. Use parameterized queries/server-side Supabase queries.
12. Keep student personal information private.
```

---

# 55. Testing Checklist

```text
[ ] PostgreSQL/Supabase project created
[ ] pgcrypto enabled
[ ] College table created
[ ] College location table created
[ ] Courses table created
[ ] College courses table created
[ ] Student profile table created
[ ] Student education table created
[ ] Student preferences table created
[ ] Favorites table created
[ ] Search history table created
[ ] College views table created
[ ] Activity table created
[ ] Admin table created
[ ] Indexes created
[ ] Triggers created
[ ] RLS enabled
[ ] RLS policies tested
[ ] Signup tested
[ ] Email/OTP verification tested
[ ] Login tested
[ ] Logout tested
[ ] Student profile creation tested
[ ] Student profile update tested
[ ] College search tested
[ ] College details tested
[ ] Location/map data tested
[ ] Favorite college tested
[ ] Search history tested
[ ] Admin college creation tested
[ ] Admin college update tested
[ ] Unauthorized student update tested
[ ] API keys protected
```

---

# 56. Final Recommendation

For this project, use:

```text
Frontend:
React / Next.js

Authentication:
Supabase Auth

Database:
PostgreSQL

Database Hosting:
Supabase

Maps:
Google Maps / Google Places API if required

AI:
Gemini API or your selected AI provider

Hosting:
Vercel / Netlify
```

The most important design decision is:

```text
Supabase Auth
      ↓
auth.users
      ↓
student_profiles
      ↓
student preferences + education + activities
```

and separately:

```text
colleges
   ↓
college_locations
   ↓
courses
   ↓
college_courses
```

This structure keeps authentication, student data, college data, location data, and activity data separated and makes the system easier to maintain and expand.
