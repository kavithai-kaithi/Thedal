-- AI College Finder - Supabase Database Setup & Seeding

-- 1. Enable extensions
CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- 2. Create tables
CREATE TABLE IF NOT EXISTS colleges (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    college_code VARCHAR(100) UNIQUE,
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

CREATE TABLE IF NOT EXISTS college_locations (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    college_id UUID NOT NULL UNIQUE REFERENCES colleges(id) ON DELETE CASCADE,
    latitude DECIMAL(10, 7) NOT NULL,
    longitude DECIMAL(10, 7) NOT NULL,
    landmark TEXT,
    map_url TEXT,
    google_place_id TEXT,
    verified BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS courses (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    course_name VARCHAR(255) NOT NULL,
    course_level VARCHAR(100),
    course_type VARCHAR(100),
    description TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE(course_name, course_level)
);

CREATE TABLE IF NOT EXISTS college_courses (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    college_id UUID NOT NULL REFERENCES colleges(id) ON DELETE CASCADE,
    course_id UUID NOT NULL REFERENCES courses(id) ON DELETE CASCADE,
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

CREATE TABLE IF NOT EXISTS student_profiles (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL UNIQUE REFERENCES auth.users(id) ON DELETE CASCADE,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100),
    email VARCHAR(255),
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
    preferred_course VARCHAR(255),
    bio TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS student_education (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    student_id UUID NOT NULL REFERENCES student_profiles(id) ON DELETE CASCADE,
    institution_name VARCHAR(255),
    education_level VARCHAR(100),
    course_name VARCHAR(255),
    board_or_university VARCHAR(255),
    passing_year INTEGER,
    percentage DECIMAL(5,2),
    cgpa DECIMAL(4,2),
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS student_preferences (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    student_id UUID NOT NULL UNIQUE REFERENCES student_profiles(id) ON DELETE CASCADE,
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

CREATE TABLE IF NOT EXISTS favorite_colleges (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    student_id UUID NOT NULL REFERENCES student_profiles(id) ON DELETE CASCADE,
    college_id UUID NOT NULL REFERENCES colleges(id) ON DELETE CASCADE,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE(student_id, college_id)
);

CREATE TABLE IF NOT EXISTS search_history (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    student_id UUID REFERENCES student_profiles(id) ON DELETE CASCADE,
    search_query TEXT,
    searched_course VARCHAR(255),
    searched_city VARCHAR(100),
    searched_district VARCHAR(100),
    searched_state VARCHAR(100),
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS college_views (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    student_id UUID REFERENCES student_profiles(id) ON DELETE CASCADE,
    college_id UUID NOT NULL REFERENCES colleges(id) ON DELETE CASCADE,
    viewed_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS student_activities (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    student_id UUID REFERENCES student_profiles(id) ON DELETE CASCADE,
    activity_type VARCHAR(100) NOT NULL,
    activity_data JSONB,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS admin_profiles (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL UNIQUE REFERENCES auth.users(id) ON DELETE CASCADE,
    full_name VARCHAR(200) NOT NULL,
    role VARCHAR(50) DEFAULT 'admin',
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 3. Triggers for updated_at
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS update_colleges_updated_at ON colleges;
CREATE TRIGGER update_colleges_updated_at BEFORE UPDATE ON colleges FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

DROP TRIGGER IF EXISTS update_student_profiles_updated_at ON student_profiles;
CREATE TRIGGER update_student_profiles_updated_at BEFORE UPDATE ON student_profiles FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

DROP TRIGGER IF EXISTS update_student_preferences_updated_at ON student_preferences;
CREATE TRIGGER update_student_preferences_updated_at BEFORE UPDATE ON student_preferences FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

DROP TRIGGER IF EXISTS update_college_locations_updated_at ON college_locations;
CREATE TRIGGER update_college_locations_updated_at BEFORE UPDATE ON college_locations FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- 4. Create Indexes
CREATE INDEX IF NOT EXISTS idx_colleges_name ON colleges(college_name);
CREATE INDEX IF NOT EXISTS idx_colleges_city ON colleges(city);
CREATE INDEX IF NOT EXISTS idx_colleges_district ON colleges(district);
CREATE INDEX IF NOT EXISTS idx_colleges_state ON colleges(state);
CREATE INDEX IF NOT EXISTS idx_college_courses_college ON college_courses(college_id);
CREATE INDEX IF NOT EXISTS idx_college_courses_course ON college_courses(course_id);
CREATE INDEX IF NOT EXISTS idx_student_profiles_user ON student_profiles(user_id);
CREATE INDEX IF NOT EXISTS idx_favorite_colleges_student ON favorite_colleges(student_id);
CREATE INDEX IF NOT EXISTS idx_search_history_student ON search_history(student_id);
CREATE INDEX IF NOT EXISTS idx_college_views_student ON college_views(student_id);
-- 5. Enable RLS and add basic select policy
ALTER TABLE colleges ALTER COLUMN college_code TYPE VARCHAR(100);

ALTER TABLE colleges ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "Anyone can view colleges" ON colleges;
CREATE POLICY "Anyone can view colleges" ON colleges FOR SELECT USING (is_active = TRUE);

ALTER TABLE college_locations ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "Anyone can view locations" ON college_locations;
CREATE POLICY "Anyone can view locations" ON college_locations FOR SELECT USING (TRUE);

-- 6. Clean existing data before seeding
TRUNCATE TABLE colleges CASCADE;

-- 7. Seed colleges and locations

-- Seeding Christian College of Engineering and Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000001', 'sn-5703', 'Christian College of Engineering and Technology', 'Engineering', 'Dindigul', 'Dindigul', 'Dindigul, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000001', 10.3673, 77.9803, 'Dindigul, Tamil Nadu', '', TRUE);

-- Seeding Jainee College of Engineering and Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000002', 'sn-5537', 'Jainee College of Engineering and Technology', 'Engineering', 'Dindigul', 'Dindigul', 'Dindigul, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000002', 10.3673, 77.9803, 'Dindigul, Tamil Nadu', '', TRUE);

-- Seeding N P R College of Engineering and Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000003', 'sn-5832', 'N P R College of Engineering and Technology', 'Engineering', 'Dindigul', 'Dindigul', 'Dindigul, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000003', 10.364222, 77.986479, 'Dindigul, Tamil Nadu', '', TRUE);

-- Seeding PSNA College of Engineering and Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000004', 'sn-5910', 'PSNA College of Engineering and Technology', 'Engineering', 'Dindigul', 'Dindigul', 'Dindigul, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000004', 10.35, 77.92, 'Dindigul, Tamil Nadu', '', TRUE);

-- Seeding R.V.S. Educational Trust Group of Institutions
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000005', 'sn-5862', 'R.V.S. Educational Trust Group of Institutions', 'Engineering', 'Dindigul', 'Dindigul', 'Dindigul, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000005', 10.3673, 77.9803, 'Dindigul, Tamil Nadu', '', TRUE);

-- Seeding R.V.S. College of Engineering
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000006', 'sn-5863', 'R.V.S. College of Engineering', 'Engineering', 'Dindigul', 'Dindigul', 'Dindigul, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000006', 10.3673, 77.9803, 'Dindigul, Tamil Nadu', '', TRUE);

-- Seeding SBM College of Engineering and Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000007', 'sn-5805', 'SBM College of Engineering and Technology', 'Engineering', 'Dindigul', 'Dindigul', 'Dindigul, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000007', 10.3673, 77.9803, 'Dindigul, Tamil Nadu', '', TRUE);

-- Seeding SSM Institute of Engineering and Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000008', 'sn-5530', 'SSM Institute of Engineering and Technology', 'Engineering', 'Dindigul', 'Dindigul', 'Dindigul, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000008', 10.3673, 77.9803, 'Dindigul, Tamil Nadu', '', TRUE);

-- Seeding Veerammal Engineering College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000009', 'sn-5851', 'Veerammal Engineering College', 'Engineering', 'Dindigul', 'Dindigul', 'Dindigul, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000009', 10.3673, 77.9803, 'Dindigul, Tamil Nadu', '', TRUE);

-- Seeding Fatima Michael College of Engineering and Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000010', 'sn-4991', 'Fatima Michael College of Engineering and Technology', 'Engineering', 'Madurai', 'Madurai', 'Madurai, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000010', 9.9252, 78.1198, 'Madurai, Tamil Nadu', '', TRUE);

-- Seeding Latha Mathavan Engineering College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000011', 'sn-4952', 'Latha Mathavan Engineering College', 'Engineering', 'Madurai', 'Madurai', 'Madurai, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000011', 10.0724732, 78.2403502, 'Madurai, Tamil Nadu', '', TRUE);

-- Seeding Mangayarkarasi College of Engineering
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000012', 'sn-4997', 'Mangayarkarasi College of Engineering', 'Engineering', 'Madurai', 'Madurai', 'Madurai, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000012', 9.9252, 78.1198, 'Madurai, Tamil Nadu', '', TRUE);

-- Seeding P.T.R. College of Engineering and Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000013', 'sn-4973', 'P.T.R. College of Engineering and Technology', 'Engineering', 'Madurai', 'Madurai', 'Madurai, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000013', 9.8744346, 78.0143466, 'Madurai, Tamil Nadu', '', TRUE);

-- Seeding Solamalai College of Engineering
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000014', 'sn-4961', 'Solamalai College of Engineering', 'Engineering', 'Madurai', 'Madurai', 'Madurai, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000014', 9.9257865, 78.1985782, 'Madurai, Tamil Nadu', '', TRUE);

-- Seeding SACS M.A.V.M.M. Engineering College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000015', 'sn-4978', 'SACS M.A.V.M.M. Engineering College', 'Engineering', 'Madurai', 'Madurai', 'Madurai, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000015', 9.9252, 78.1198, 'Madurai, Tamil Nadu', '', TRUE);

-- Seeding Thiagarajar College of Engineering
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000016', 'sn-4981', 'Thiagarajar College of Engineering', 'Engineering', 'Madurai', 'Madurai', 'Madurai, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000016', 9.8816162, 78.0834328, 'Madurai, Tamil Nadu', '', TRUE);

-- Seeding Ultra College of Engineering and Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000017', 'sn-4987', 'Ultra College of Engineering and Technology', 'Engineering', 'Madurai', 'Madurai', 'Madurai, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000017', 9.9721129, 78.2106261, 'Madurai, Tamil Nadu', '', TRUE);

-- Seeding Vaigai College of Engineering
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000018', 'sn-4988', 'Vaigai College of Engineering', 'Engineering', 'Madurai', 'Madurai', 'Madurai, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000018', 9.9252, 78.1198, 'Madurai, Tamil Nadu', '', TRUE);

-- Seeding Velammal College of Engineering and Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000019', 'sn-4989', 'Velammal College of Engineering and Technology', 'Engineering', 'Madurai', 'Madurai', 'Madurai, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000019', 9.9252, 78.1198, 'Madurai, Tamil Nadu', '', TRUE);

-- Seeding Ganapathy Chettiar College of Engineering and Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000020', 'sn-4672', 'Ganapathy Chettiar College of Engineering and Technology', 'Engineering', 'Ramanathapuram', 'Ramanathapuram', 'Ramanathapuram, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000020', 9.3639, 78.8394, 'Ramanathapuram, Tamil Nadu', '', TRUE);

-- Seeding Mohamed Sathak Engineering College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000021', 'sn-4671', 'Mohamed Sathak Engineering College', 'Engineering', 'Ramanathapuram', 'Ramanathapuram', 'Ramanathapuram, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000021', 9.3639, 78.8394, 'Ramanathapuram, Tamil Nadu', '', TRUE);

-- Seeding Syed Ammal Engineering College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000022', 'sn-4673', 'Syed Ammal Engineering College', 'Engineering', 'Ramanathapuram', 'Ramanathapuram', 'Ramanathapuram, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000022', 9.3639, 78.8394, 'Ramanathapuram, Tamil Nadu', '', TRUE);

-- Seeding Alagappa Chettiar Government College of Engineering and Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000023', 'sn-4916', 'Alagappa Chettiar Government College of Engineering and Technology', 'Engineering', 'Sivaganga', 'Sivaganga', 'Karaikudi, Sivaganga, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000023', 10.0786, 78.7824, 'Karaikudi, Sivaganga, Tamil Nadu', '', TRUE);

-- Seeding K.L.N. College of Engineering
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000024', 'sn-4913', 'K.L.N. College of Engineering', 'Engineering', 'Sivaganga', 'Sivaganga', 'Sivaganga, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000024', 9.8433, 78.4809, 'Sivaganga, Tamil Nadu', '', TRUE);

-- Seeding Karaikudi Institute of Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000025', 'sn-4914', 'Karaikudi Institute of Technology', 'Engineering', 'Sivaganga', 'Sivaganga', 'Sivaganga, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000025', 9.8433, 78.4809, 'Sivaganga, Tamil Nadu', '', TRUE);

-- Seeding SRM Madurai College for Engineering and Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000026', 'sn-4915', 'SRM Madurai College for Engineering and Technology', 'Engineering', 'Sivaganga', 'Sivaganga', 'Sivaganga, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000026', 9.8433, 78.4809, 'Sivaganga, Tamil Nadu', '', TRUE);

-- Seeding Pandian Saraswathi Yadav Engineering College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000027', 'sn-4918', 'Pandian Saraswathi Yadav Engineering College', 'Engineering', 'Sivaganga', 'Sivaganga', 'Sivaganga, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000027', 9.8433, 78.4809, 'Sivaganga, Tamil Nadu', '', TRUE);

-- Seeding Sri Raaja Raajan College of Engineering and Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000028', 'sn-4919', 'Sri Raaja Raajan College of Engineering and Technology', 'Engineering', 'Sivaganga', 'Sivaganga', 'Sivaganga, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000028', 9.8433, 78.4809, 'Sivaganga, Tamil Nadu', '', TRUE);

-- Seeding St. Michael College of Engineering and Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000029', 'sn-4920', 'St. Michael College of Engineering and Technology', 'Engineering', 'Sivaganga', 'Sivaganga', 'Sivaganga, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000029', 9.8433, 78.4809, 'Sivaganga, Tamil Nadu', '', TRUE);

-- Seeding Bharath Niketan Engineering College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000030', 'sn-5701', 'Bharath Niketan Engineering College', 'Engineering', 'Theni', 'Theni', 'Theni, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000030', 10.0104, 77.4768, 'Theni, Tamil Nadu', '', TRUE);

-- Seeding Government College of Engineering Bodiyanayakkanur
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000031', 'sn-5702', 'Government College of Engineering Bodiyanayakkanur', 'Engineering', 'Theni', 'Theni', 'Theni, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000031', 10.0104, 77.4768, 'Theni, Tamil Nadu', '', TRUE);

-- Seeding Nadar Saraswathi College of Engineering and Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000032', 'sn-5704', 'Nadar Saraswathi College of Engineering and Technology', 'Engineering', 'Theni', 'Theni', 'Theni, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000032', 10.0365198, 77.5112138, 'Theni, Tamil Nadu', '', TRUE);

-- Seeding Theni Kammavar Sangam College of Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000033', 'sn-5705', 'Theni Kammavar Sangam College of Technology', 'Engineering', 'Theni', 'Theni', 'Theni, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000033', 10.0104, 77.4768, 'Theni, Tamil Nadu', '', TRUE);

-- Seeding Amrita College of Engineering and Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000034', 'sn-2660', 'Amrita College of Engineering and Technology', 'Engineering', 'Kanyakumari', 'Kanyakumari', 'Kanyakumari, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000034', 8.1884, 77.4291, 'Kanyakumari, Tamil Nadu', '', TRUE);

-- Seeding Annai Vailankanni College of Engineering
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000035', 'sn-2661', 'Annai Vailankanni College of Engineering', 'Engineering', 'Kanyakumari', 'Kanyakumari', 'Kanyakumari, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000035', 8.1884, 77.4291, 'Kanyakumari, Tamil Nadu', '', TRUE);

-- Seeding Arunachala College of Engineering for Women
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000036', 'sn-2662', 'Arunachala College of Engineering for Women', 'Engineering', 'Kanyakumari', 'Kanyakumari', 'Kanyakumari, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000036', 8.1884, 77.4291, 'Kanyakumari, Tamil Nadu', '', TRUE);

-- Seeding Bethlahem Institute of Engineering
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000037', 'sn-2663', 'Bethlahem Institute of Engineering', 'Engineering', 'Kanyakumari', 'Kanyakumari', 'Kanyakumari, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000037', 8.1884, 77.4291, 'Kanyakumari, Tamil Nadu', '', TRUE);

-- Seeding C.S.I. Institute of Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000038', 'sn-2664', 'C.S.I. Institute of Technology', 'Engineering', 'Kanyakumari', 'Kanyakumari', 'Kanyakumari, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000038', 8.1884, 77.4291, 'Kanyakumari, Tamil Nadu', '', TRUE);

-- Seeding DMI Engineering College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000039', 'sn-2665', 'DMI Engineering College', 'Engineering', 'Kanyakumari', 'Kanyakumari', 'Kanyakumari, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000039', 8.1884, 77.4291, 'Kanyakumari, Tamil Nadu', '', TRUE);

-- Seeding Good Shepherd College of Engineering and Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000040', 'sn-2666', 'Good Shepherd College of Engineering and Technology', 'Engineering', 'Kanyakumari', 'Kanyakumari', 'Kanyakumari, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000040', 8.1884, 77.4291, 'Kanyakumari, Tamil Nadu', '', TRUE);

-- Seeding Immanuel Arasar J J College of Engineering
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000041', 'sn-2667', 'Immanuel Arasar J J College of Engineering', 'Engineering', 'Kanyakumari', 'Kanyakumari', 'Kanyakumari, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000041', 8.1884, 77.4291, 'Kanyakumari, Tamil Nadu', '', TRUE);

-- Seeding Jayamatha Engineering College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000042', 'sn-2668', 'Jayamatha Engineering College', 'Engineering', 'Kanyakumari', 'Kanyakumari', 'Kanyakumari, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000042', 8.2649447, 77.5510578, 'Kanyakumari, Tamil Nadu', '', TRUE);

-- Seeding Lord Jegannath College of Engineering and Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000043', 'sn-2669', 'Lord Jegannath College of Engineering and Technology', 'Engineering', 'Kanyakumari', 'Kanyakumari', 'Kanyakumari, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000043', 8.1884, 77.4291, 'Kanyakumari, Tamil Nadu', '', TRUE);

-- Seeding Loyola Institute of Technology and Science
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000044', 'sn-2670', 'Loyola Institute of Technology and Science', 'Engineering', 'Kanyakumari', 'Kanyakumari', 'Kanyakumari, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000044', 8.1884, 77.4291, 'Kanyakumari, Tamil Nadu', '', TRUE);

-- Seeding Lourdes Mount College of Engineering Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000045', 'sn-2671', 'Lourdes Mount College of Engineering Technology', 'Engineering', 'Kanyakumari', 'Kanyakumari', 'Kanyakumari, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000045', 8.1884, 77.4291, 'Kanyakumari, Tamil Nadu', '', TRUE);

-- Seeding M.E.T. Engineering College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000046', 'sn-2672', 'M.E.T. Engineering College', 'Engineering', 'Kanyakumari', 'Kanyakumari', 'Kanyakumari, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000046', 8.1884, 77.4291, 'Kanyakumari, Tamil Nadu', '', TRUE);

-- Seeding MAR Ephraem College of Engineering and Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000047', 'sn-2673', 'MAR Ephraem College of Engineering and Technology', 'Engineering', 'Kanyakumari', 'Kanyakumari', 'Kanyakumari, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000047', 8.1884, 77.4291, 'Kanyakumari, Tamil Nadu', '', TRUE);

-- Seeding Maria College of Engineering and Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000048', 'sn-2674', 'Maria College of Engineering and Technology', 'Engineering', 'Kanyakumari', 'Kanyakumari', 'Kanyakumari, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000048', 8.3282135, 77.2586192, 'Kanyakumari, Tamil Nadu', '', TRUE);

-- Seeding Marthandam College of Engineering and Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000049', 'sn-2675', 'Marthandam College of Engineering and Technology', 'Engineering', 'Kanyakumari', 'Kanyakumari', 'Kanyakumari, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000049', 8.1884, 77.4291, 'Kanyakumari, Tamil Nadu', '', TRUE);

-- Seeding Narayanaguru College of Engineering
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000050', 'sn-2676', 'Narayanaguru College of Engineering', 'Engineering', 'Kanyakumari', 'Kanyakumari', 'Kanyakumari, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000050', 8.1884, 77.4291, 'Kanyakumari, Tamil Nadu', '', TRUE);

-- Seeding Noorul Islam College of Engineering and Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000051', 'sn-2677', 'Noorul Islam College of Engineering and Technology', 'Engineering', 'Kanyakumari', 'Kanyakumari', 'Kanyakumari, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000051', 8.1884, 77.4291, 'Kanyakumari, Tamil Nadu', '', TRUE);

-- Seeding Ponjesly College of Engineering
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000052', 'sn-2678', 'Ponjesly College of Engineering', 'Engineering', 'Kanyakumari', 'Kanyakumari', 'Kanyakumari, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000052', 8.1884, 77.4291, 'Kanyakumari, Tamil Nadu', '', TRUE);

-- Seeding Rajas Institute of Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000053', 'sn-2679', 'Rajas Institute of Technology', 'Engineering', 'Kanyakumari', 'Kanyakumari', 'Kanyakumari, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000053', 8.1884, 77.4291, 'Kanyakumari, Tamil Nadu', '', TRUE);

-- Seeding Rohini College of Engineering and Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000054', 'sn-2680', 'Rohini College of Engineering and Technology', 'Engineering', 'Kanyakumari', 'Kanyakumari', 'Kanyakumari, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000054', 8.1884, 77.4291, 'Kanyakumari, Tamil Nadu', '', TRUE);

-- Seeding Stella Marys College of Engineering
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000055', 'sn-2681', 'Stella Marys College of Engineering', 'Engineering', 'Kanyakumari', 'Kanyakumari', 'Kanyakumari, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000055', 8.1326085, 77.3441943, 'Kanyakumari, Tamil Nadu', '', TRUE);

-- Seeding Satyam College of Engineering and Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000056', 'sn-2682', 'Satyam College of Engineering and Technology', 'Engineering', 'Kanyakumari', 'Kanyakumari', 'Kanyakumari, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000056', 8.1884, 77.4291, 'Kanyakumari, Tamil Nadu', '', TRUE);

-- Seeding Sivaji College of Engineering and Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000057', 'sn-2683', 'Sivaji College of Engineering and Technology', 'Engineering', 'Kanyakumari', 'Kanyakumari', 'Kanyakumari, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000057', 8.1884, 77.4291, 'Kanyakumari, Tamil Nadu', '', TRUE);

-- Seeding St. Xaviers Catholic College of Engineering
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000058', 'sn-2684', 'St. Xaviers Catholic College of Engineering', 'Engineering', 'Kanyakumari', 'Kanyakumari', 'Nagercoil, Kanyakumari, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000058', 8.192, 77.4356, 'Nagercoil, Kanyakumari, Tamil Nadu', '', TRUE);

-- Seeding Sun College of Engineering and Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000059', 'sn-2685', 'Sun College of Engineering and Technology', 'Engineering', 'Kanyakumari', 'Kanyakumari', 'Kanyakumari, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000059', 8.1884, 77.4291, 'Kanyakumari, Tamil Nadu', '', TRUE);

-- Seeding Udaya School of Engineering
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000060', 'sn-2686', 'Udaya School of Engineering', 'Engineering', 'Kanyakumari', 'Kanyakumari', 'Kanyakumari, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000060', 8.1884, 77.4291, 'Kanyakumari, Tamil Nadu', '', TRUE);

-- Seeding VINS Christian College of Engineering
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000061', 'sn-2687', 'VINS Christian College of Engineering', 'Engineering', 'Kanyakumari', 'Kanyakumari', 'Kanyakumari, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000061', 8.1884, 77.4291, 'Kanyakumari, Tamil Nadu', '', TRUE);

-- Seeding Cape Institute of Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000062', 'sn-2688', 'Cape Institute of Technology', 'Engineering', 'Tirunelveli', 'Tirunelveli', 'Tirunelveli, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000062', 8.7139, 77.7567, 'Tirunelveli, Tamil Nadu', '', TRUE);

-- Seeding Einstein College of Engineering
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000063', 'sn-2689', 'Einstein College of Engineering', 'Engineering', 'Tirunelveli', 'Tirunelveli', 'Tirunelveli, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000063', 8.7824973, 77.6123532, 'Tirunelveli, Tamil Nadu', '', TRUE);

-- Seeding Francis Xavier Engineering College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000064', 'sn-2690', 'Francis Xavier Engineering College', 'Engineering', 'Tirunelveli', 'Tirunelveli', 'Tirunelveli, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000064', 8.7139, 77.7567, 'Tirunelveli, Tamil Nadu', '', TRUE);

-- Seeding Government College of Engineering Tirunelveli
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000065', 'sn-2691', 'Government College of Engineering Tirunelveli', 'Engineering', 'Tirunelveli', 'Tirunelveli', 'Tirunelveli, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000065', 8.6871836, 77.7258209, 'Tirunelveli, Tamil Nadu', '', TRUE);

-- Seeding Nellai College of Engineering
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000066', 'sn-2692', 'Nellai College of Engineering', 'Engineering', 'Tirunelveli', 'Tirunelveli', 'Tirunelveli, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000066', 8.7139, 77.7567, 'Tirunelveli, Tamil Nadu', '', TRUE);

-- Seeding PET Engineering College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000067', 'sn-2693', 'PET Engineering College', 'Engineering', 'Tirunelveli', 'Tirunelveli', 'Tirunelveli, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000067', 8.3682526, 77.6370636, 'Tirunelveli, Tamil Nadu', '', TRUE);

-- Seeding PSN College of Engineering and Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000068', 'sn-2694', 'PSN College of Engineering and Technology', 'Engineering', 'Tirunelveli', 'Tirunelveli', 'Tirunelveli, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000068', 8.7139, 77.7567, 'Tirunelveli, Tamil Nadu', '', TRUE);

-- Seeding PSN Engineering College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000069', 'sn-2695', 'PSN Engineering College', 'Engineering', 'Tirunelveli', 'Tirunelveli', 'Tirunelveli, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000069', 8.6391871, 77.6414608, 'Tirunelveli, Tamil Nadu', '', TRUE);

-- Seeding PSN Institute of Technology and Science
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000070', 'sn-2696', 'PSN Institute of Technology and Science', 'Engineering', 'Tirunelveli', 'Tirunelveli', 'Tirunelveli, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000070', 8.7139, 77.7567, 'Tirunelveli, Tamil Nadu', '', TRUE);

-- Seeding SCAD College of Engineering and Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000071', 'sn-2697', 'SCAD College of Engineering and Technology', 'Engineering', 'Tirunelveli', 'Tirunelveli', 'Tirunelveli, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000071', 8.7139, 77.7567, 'Tirunelveli, Tamil Nadu', '', TRUE);

-- Seeding Thamirabharani Engineering College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000072', 'sn-2698', 'Thamirabharani Engineering College', 'Engineering', 'Tirunelveli', 'Tirunelveli', 'Tirunelveli, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000072', 8.7733774, 77.6965253, 'Tirunelveli, Tamil Nadu', '', TRUE);

-- Seeding Universal College of Engineering and Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000073', 'sn-2699', 'Universal College of Engineering and Technology', 'Engineering', 'Tirunelveli', 'Tirunelveli', 'Tirunelveli, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000073', 8.7139, 77.7567, 'Tirunelveli, Tamil Nadu', '', TRUE);

-- Seeding A.R. College of Engineering and Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000074', 'sn-2700', 'A.R. College of Engineering and Technology', 'Engineering', 'Tenkasi', 'Tenkasi', 'Tenkasi, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000074', 8.9595, 77.315, 'Tenkasi, Tamil Nadu', '', TRUE);

-- Seeding J P College of Engineering
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000075', 'sn-2701', 'J P College of Engineering', 'Engineering', 'Tenkasi', 'Tenkasi', 'Tenkasi, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000075', 8.9595, 77.315, 'Tenkasi, Tamil Nadu', '', TRUE);

-- Seeding Mahakavi Bharathiyar College of Engineering and Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000076', 'sn-2702', 'Mahakavi Bharathiyar College of Engineering and Technology', 'Engineering', 'Tenkasi', 'Tenkasi', 'Tenkasi, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000076', 8.9595, 77.315, 'Tenkasi, Tamil Nadu', '', TRUE);

-- Seeding S.Veerasamy Chettiar College of Engineering and Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000077', 'sn-2703', 'S.Veerasamy Chettiar College of Engineering and Technology', 'Engineering', 'Tenkasi', 'Tenkasi', 'Tenkasi, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000077', 8.9595, 77.315, 'Tenkasi, Tamil Nadu', '', TRUE);

-- Seeding Sardar Raja College of Engineering
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000078', 'sn-2704', 'Sardar Raja College of Engineering', 'Engineering', 'Tenkasi', 'Tenkasi', 'Tenkasi, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000078', 8.9595, 77.315, 'Tenkasi, Tamil Nadu', '', TRUE);

-- Seeding Dr. G.U. Pope College of Engineering
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000079', 'sn-2705', 'Dr. G.U. Pope College of Engineering', 'Engineering', 'Thoothukudi', 'Thoothukudi', 'Thoothukudi, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000079', 8.7642, 78.1348, 'Thoothukudi, Tamil Nadu', '', TRUE);

-- Seeding Dr. Sivanthi Aditanar College of Engineering
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000080', 'sn-2706', 'Dr. Sivanthi Aditanar College of Engineering', 'Engineering', 'Thoothukudi', 'Thoothukudi', 'Thoothukudi, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000080', 8.5225785, 78.0897208, 'Thoothukudi, Tamil Nadu', '', TRUE);

-- Seeding Grace College of Engineering
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000081', 'sn-2707', 'Grace College of Engineering', 'Engineering', 'Thoothukudi', 'Thoothukudi', 'Thoothukudi, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000081', 8.7247079, 78.1086466, 'Thoothukudi, Tamil Nadu', '', TRUE);

-- Seeding Holy Cross Engineering College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000082', 'sn-2708', 'Holy Cross Engineering College', 'Engineering', 'Thoothukudi', 'Thoothukudi', 'Thoothukudi, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000082', 8.7642, 78.1348, 'Thoothukudi, Tamil Nadu', '', TRUE);

-- Seeding Infant Jesus College of Engineering
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000083', 'sn-2709', 'Infant Jesus College of Engineering', 'Engineering', 'Thoothukudi', 'Thoothukudi', 'Thoothukudi, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000083', 8.7334076, 77.8813777, 'Thoothukudi, Tamil Nadu', '', TRUE);

-- Seeding Jayaraj Annapackiam CSI College of Engineering
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000084', 'sn-2710', 'Jayaraj Annapackiam CSI College of Engineering', 'Engineering', 'Thoothukudi', 'Thoothukudi', 'Thoothukudi, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000084', 8.5384954, 77.9702533, 'Thoothukudi, Tamil Nadu', '', TRUE);

-- Seeding National Engineering College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000085', 'sn-2711', 'National Engineering College', 'Engineering', 'Thoothukudi', 'Thoothukudi', 'Kovilpatti, Thoothukudi, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000085', 9.147855, 77.8348368, 'Kovilpatti, Thoothukudi, Tamil Nadu', '', TRUE);

-- Seeding St. Mother Theresa Engineering College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000086', 'sn-2712', 'St. Mother Theresa Engineering College', 'Engineering', 'Thoothukudi', 'Thoothukudi', 'Thoothukudi, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000086', 8.7369064, 78.0142891, 'Thoothukudi, Tamil Nadu', '', TRUE);

-- Seeding Unnamalai Institute of Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000087', 'sn-2713', 'Unnamalai Institute of Technology', 'Engineering', 'Thoothukudi', 'Thoothukudi', 'Thoothukudi, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000087', 8.7642, 78.1348, 'Thoothukudi, Tamil Nadu', '', TRUE);

-- Seeding V V College of Engineering
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000088', 'sn-2714', 'V V College of Engineering', 'Engineering', 'Thoothukudi', 'Thoothukudi', 'Thoothukudi, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000088', 8.3706081, 77.856835, 'Thoothukudi, Tamil Nadu', '', TRUE);

-- Seeding AAA College of Engineering and Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000089', 'sn-4670', 'AAA College of Engineering and Technology', 'Engineering', 'Virudhunagar', 'Virudhunagar', 'Virudhunagar, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000089', 9.568, 77.9624, 'Virudhunagar, Tamil Nadu', '', TRUE);

-- Seeding Arul Tharum VPMM College of Engineering and Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000090', 'sn-4671b', 'Arul Tharum VPMM College of Engineering and Technology', 'Engineering', 'Virudhunagar', 'Virudhunagar', 'Virudhunagar, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000090', 9.568, 77.9624, 'Virudhunagar, Tamil Nadu', '', TRUE);

-- Seeding Kamaraj College of Engineering and Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000091', 'sn-4674', 'Kamaraj College of Engineering and Technology', 'Engineering', 'Virudhunagar', 'Virudhunagar', 'Virudhunagar, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000091', 9.6727477, 77.9647503, 'Virudhunagar, Tamil Nadu', '', TRUE);

-- Seeding Mepco Schlenk Engineering College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000092', 'sn-4960', 'Mepco Schlenk Engineering College', 'Engineering', 'Virudhunagar', 'Virudhunagar', 'Sivakasi, Virudhunagar, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000092', 9.5252922, 77.8914, 'Sivakasi, Virudhunagar, Tamil Nadu', '', TRUE);

-- Seeding P.S.R. Engineering College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000093', 'sn-4675', 'P.S.R. Engineering College', 'Engineering', 'Virudhunagar', 'Virudhunagar', 'Virudhunagar, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000093', 9.568, 77.9624, 'Virudhunagar, Tamil Nadu', '', TRUE);

-- Seeding P.S.R.R College of Engineering
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000094', 'sn-4677', 'P.S.R.R College of Engineering', 'Engineering', 'Virudhunagar', 'Virudhunagar', 'Virudhunagar, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000094', 9.568, 77.9624, 'Virudhunagar, Tamil Nadu', '', TRUE);

-- Seeding Ramco Institute of Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000095', 'sn-4678', 'Ramco Institute of Technology', 'Engineering', 'Virudhunagar', 'Virudhunagar', 'Rajapalayam, Virudhunagar, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000095', 9.4827312, 77.5139956, 'Rajapalayam, Virudhunagar, Tamil Nadu', '', TRUE);

-- Seeding Renganayagi Varatharaj College of Engineering
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000096', 'sn-4676', 'Renganayagi Varatharaj College of Engineering', 'Engineering', 'Virudhunagar', 'Virudhunagar', 'Virudhunagar, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000096', 9.568, 77.9624, 'Virudhunagar, Tamil Nadu', '', TRUE);

-- Seeding Sethu Institute of Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000097', 'sn-4917', 'Sethu Institute of Technology', 'Engineering', 'Virudhunagar', 'Virudhunagar', 'Virudhunagar, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000097', 9.568, 77.9624, 'Virudhunagar, Tamil Nadu', '', TRUE);

-- Seeding Sree Sowdambika College of Engineering
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000098', 'sn-4970', 'Sree Sowdambika College of Engineering', 'Engineering', 'Virudhunagar', 'Virudhunagar', 'Virudhunagar, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000098', 9.4643205, 78.0987955, 'Virudhunagar, Tamil Nadu', '', TRUE);

-- Seeding Sri Vidya College of Engineering and Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000099', 'sn-4996', 'Sri Vidya College of Engineering and Technology', 'Engineering', 'Virudhunagar', 'Virudhunagar', 'Virudhunagar, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000099', 9.5835613, 77.9286565, 'Virudhunagar, Tamil Nadu', '', TRUE);

-- Seeding Kalasalingam University
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000100', 'sn-kalasalingam', 'Kalasalingam University', 'Engineering', 'Krishnankovil', 'Krishnankovil', 'Krishnankovil, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000100', 9.578, 77.678, 'Krishnankovil, Tamil Nadu', '', TRUE);

-- Seeding Central Institute of Petrochemicals Engineering and Technology (CIPET)
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000101', 'out-chennai-1', 'Central Institute of Petrochemicals Engineering and Technology (CIPET)', 'Engineering', 'Chennai', 'Chennai', 'Guindy, Chennai, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000101', 13.116359, 80.292312, 'Guindy, Chennai, Tamil Nadu', 'https://www.google.com/maps/search/?api=1&query=Central%20Institute%20of%20Petrochemicals%20Engineering%20and%20Technology%20%28CIPET%29%2C%20Chennai%2C%20Tamil%20Nadu', TRUE);

-- Seeding Jawahar Engineering College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000102', 'out-chennai-2', 'Jawahar Engineering College', 'Engineering', 'Chennai', 'Chennai', 'Chennai, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000102', 13.119072, 80.254054, 'Chennai, Tamil Nadu', 'https://www.google.com/maps/search/?api=1&query=Jawahar%20Engineering%20College%2C%20Chennai%2C%20Tamil%20Nadu', TRUE);

-- Seeding Loyola-ICAM College of Engineering and Technology (LICET)
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000103', 'out-chennai-3', 'Loyola-ICAM College of Engineering and Technology (LICET)', 'Engineering', 'Chennai', 'Chennai', 'Loyola Campus, Nungambakkam, Chennai, Tamil Nadu 600034', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000103', 13.088345, 80.2311, 'Loyola Campus, Nungambakkam, Chennai, Tamil Nadu 600034', 'https://www.google.com/maps/search/?api=1&query=Loyola%E2%80%93ICAM%20College%20of%20Engineering%20and%20Technology%20%28LICET%29%2C%20Chennai%2C%20Tamil%20Nadu', TRUE);

-- Seeding Meenakshi College of Engineering
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000104', 'out-chennai-4', 'Meenakshi College of Engineering', 'Engineering', 'Chennai', 'Chennai', 'Chennai, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000104', 13.052428, 80.244554, 'Chennai, Tamil Nadu', 'https://www.google.com/maps/search/?api=1&query=Meenakshi%20College%20of%20Engineering%2C%20Chennai%2C%20Tamil%20Nadu', TRUE);

-- Seeding Meenakshi Sundararajan Engineering College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000105', 'out-chennai-5', 'Meenakshi Sundararajan Engineering College', 'Engineering', 'Chennai', 'Chennai', '363, Arcot Road, Kodambakkam, Chennai, Tamil Nadu 600024', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000105', 13.044343, 80.282046, '363, Arcot Road, Kodambakkam, Chennai, Tamil Nadu 600024', 'https://www.google.com/maps/search/?api=1&query=Meenakshi%20Sundararajan%20Engineering%20College%2C%20Chennai%2C%20Tamil%20Nadu', TRUE);

-- Seeding National Institute of Technical Teachers Training and Research
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000106', 'out-chennai-6', 'National Institute of Technical Teachers Training and Research', 'Engineering', 'Chennai', 'Chennai', 'Chennai, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000106', 13.071523, 80.309107, 'Chennai, Tamil Nadu', 'https://www.google.com/maps/search/?api=1&query=National%20Institute%20of%20Technical%20Teachers%20Training%20and%20Research%2C%20Chennai%2C%20Tamil%20Nadu', TRUE);

-- Seeding Panimalar Engineering College - Chennai City Campus
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000107', 'out-chennai-7', 'Panimalar Engineering College - Chennai City Campus', 'Engineering', 'Chennai', 'Chennai', 'Chennai, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000107', 13.108979, 80.300856, 'Chennai, Tamil Nadu', 'https://www.google.com/maps/search/?api=1&query=Panimalar%20Engineering%20College%20%E2%80%93%20Chennai%20City%20Campus%2C%20Chennai%2C%20Tamil%20Nadu', TRUE);

-- Seeding Agni College of Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000108', 'out-chengalpattu-8', 'Agni College of Technology', 'Engineering', 'Chengalpattu', 'Chengalpattu', 'Chengalpattu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000108', 12.723674, 79.97778, 'Chengalpattu', 'https://www.google.com/maps/search/?api=1&query=Agni%20College%20of%20Technology%2C%20Chengalpattu%2C%20Tamil%20Nadu', TRUE);

-- Seeding Anand Institute of Higher Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000109', 'out-chengalpattu-9', 'Anand Institute of Higher Technology', 'Engineering', 'Chengalpattu', 'Chengalpattu', 'Chengalpattu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000109', 12.700585, 79.947155, 'Chengalpattu', 'https://www.google.com/maps/search/?api=1&query=Anand%20Institute%20of%20Higher%20Technology%2C%20Chengalpattu%2C%20Tamil%20Nadu', TRUE);

-- Seeding Asan Memorial College of Engineering and Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000110', 'out-chengalpattu-10', 'Asan Memorial College of Engineering and Technology', 'Engineering', 'Chengalpattu', 'Chengalpattu', 'Chengalpattu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000110', 12.662339, 79.950037, 'Chengalpattu', 'https://www.google.com/maps/search/?api=1&query=Asan%20Memorial%20College%20of%20Engineering%20and%20Technology%2C%20Chengalpattu%2C%20Tamil%20Nadu', TRUE);

-- Seeding Dhanalakshmi Srinivasan College of Engineering and Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000111', 'out-chengalpattu-11', 'Dhanalakshmi Srinivasan College of Engineering and Technology', 'Engineering', 'Chengalpattu', 'Chengalpattu', 'Chengalpattu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000111', 12.6441, 79.983777, 'Chengalpattu', 'https://www.google.com/maps/search/?api=1&query=Dhanalakshmi%20Srinivasan%20College%20of%20Engineering%20and%20Technology%2C%20Chengalpattu%2C%20Tamil%20Nadu', TRUE);

-- Seeding Hindustan Institute of Technology and Science
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000112', 'out-chengalpattu-12', 'Hindustan Institute of Technology and Science', 'Engineering', 'Padur/Kelambakkam', 'Padur/Kelambakkam', 'Padur/Kelambakkam, Chengalpattu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000112', 12.662637, 80.017354, 'Padur/Kelambakkam, Chengalpattu', 'https://www.google.com/maps/search/?api=1&query=Hindustan%20Institute%20of%20Technology%20and%20Science%2C%20Chengalpattu%2C%20Tamil%20Nadu', TRUE);

-- Seeding KCG College of Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000113', 'out-chengalpattu-13', 'KCG College of Technology', 'Engineering', 'Chennai region', 'Chennai region', 'Karapakkam, Chennai region, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000113', 12.700907, 80.019898, 'Karapakkam, Chennai region, Tamil Nadu', 'https://www.google.com/maps/search/?api=1&query=KCG%20College%20of%20Technology%2C%20Chengalpattu%2C%20Tamil%20Nadu', TRUE);

-- Seeding Karpaga Vinayaga College of Engineering and Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000114', 'out-chengalpattu-14', 'Karpaga Vinayaga College of Engineering and Technology', 'Engineering', 'Chengalpattu', 'Chengalpattu', 'Chengalpattu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000114', 12.723724, 79.989069, 'Chengalpattu', 'https://www.google.com/maps/search/?api=1&query=Karpaga%20Vinayaga%20College%20of%20Engineering%20and%20Technology%2C%20Chengalpattu%2C%20Tamil%20Nadu', TRUE);

-- Seeding St. Joseph's College of Engineering
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000115', 'out-chengalpattu-15', 'St. Joseph''s College of Engineering', 'Engineering', 'Chennai region', 'Chennai region', 'Semmancheri, Chennai region, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000115', 12.710112, 79.953212, 'Semmancheri, Chennai region, Tamil Nadu', 'https://www.google.com/maps/search/?api=1&query=St.%20Joseph%E2%80%99s%20College%20of%20Engineering%2C%20Chengalpattu%2C%20Tamil%20Nadu', TRUE);

-- Seeding Tagore Engineering College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000116', 'out-chengalpattu-16', 'Tagore Engineering College', 'Engineering', 'Chengalpattu', 'Chengalpattu', 'Chengalpattu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000116', 12.672584, 79.945294, 'Chengalpattu', 'https://www.google.com/maps/search/?api=1&query=Tagore%20Engineering%20College%2C%20Chengalpattu%2C%20Tamil%20Nadu', TRUE);

-- Seeding Adhi College of Engineering and Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000117', 'out-kancheepuram-17', 'Adhi College of Engineering and Technology', 'Engineering', 'Kancheepuram', 'Kancheepuram', 'Kancheepuram', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000117', 12.795744, 79.692593, 'Kancheepuram', 'https://www.google.com/maps/search/?api=1&query=Adhi%20College%20of%20Engineering%20and%20Technology%2C%20Kancheepuram%2C%20Tamil%20Nadu', TRUE);

-- Seeding Apollo Engineering College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000118', 'out-kancheepuram-18', 'Apollo Engineering College', 'Engineering', 'Kancheepuram', 'Kancheepuram', 'Kancheepuram', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000118', 12.804161, 79.730013, 'Kancheepuram', 'https://www.google.com/maps/search/?api=1&query=Apollo%20Engineering%20College%2C%20Kancheepuram%2C%20Tamil%20Nadu', TRUE);

-- Seeding ARM College of Engineering and Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000119', 'out-kancheepuram-19', 'ARM College of Engineering and Technology', 'Engineering', 'Kancheepuram', 'Kancheepuram', 'Kancheepuram', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000119', 12.840195, 79.743148, 'Kancheepuram', 'https://www.google.com/maps/search/?api=1&query=ARM%20College%20of%20Engineering%20and%20Technology%2C%20Kancheepuram%2C%20Tamil%20Nadu', TRUE);

-- Seeding A R S College of Engineering
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000120', 'out-kancheepuram-20', 'A R S College of Engineering', 'Engineering', 'Kancheepuram', 'Kancheepuram', 'Kancheepuram', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000120', 12.870718, 79.719923, 'Kancheepuram', 'https://www.google.com/maps/search/?api=1&query=A%20R%20S%20College%20of%20Engineering%2C%20Kancheepuram%2C%20Tamil%20Nadu', TRUE);

-- Seeding Chennai Institute of Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000121', 'out-kancheepuram-21', 'Chennai Institute of Technology', 'Engineering', 'Kundrathur', 'Kundrathur', 'Sarathy Nagar, Kundrathur, Tamil Nadu 600133', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000121', 12.867666, 79.681691, 'Sarathy Nagar, Kundrathur, Tamil Nadu 600133', 'https://www.google.com/maps/search/?api=1&query=Chennai%20Institute%20of%20Technology%2C%20Kancheepuram%2C%20Tamil%20Nadu', TRUE);

-- Seeding Chennai Institute of Technology and Applied Research
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000122', 'out-kancheepuram-22', 'Chennai Institute of Technology and Applied Research', 'Engineering', 'Kancheepuram', 'Kancheepuram', 'Kancheepuram', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000122', 12.833846, 79.663602, 'Kancheepuram', 'https://www.google.com/maps/search/?api=1&query=Chennai%20Institute%20of%20Technology%20and%20Applied%20Research%2C%20Kancheepuram%2C%20Tamil%20Nadu', TRUE);

-- Seeding D.M.I. College of Engineering
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000123', 'out-kancheepuram-23', 'D.M.I. College of Engineering', 'Engineering', 'Nazarethpet', 'Nazarethpet', 'NH-48, Palanchur, Nazarethpet, Tamil Nadu 600123', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000123', 12.800351, 79.682287, 'NH-48, Palanchur, Nazarethpet, Tamil Nadu 600123', 'https://www.google.com/maps/search/?api=1&query=D.M.I.%20College%20of%20Engineering%2C%20Kancheepuram%2C%20Tamil%20Nadu', TRUE);

-- Seeding Dhaanish Ahmed College of Engineering
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000124', 'out-kancheepuram-24', 'Dhaanish Ahmed College of Engineering', 'Engineering', 'Kancheepuram', 'Kancheepuram', 'Kancheepuram', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000124', 12.797977, 79.720567, 'Kancheepuram', 'https://www.google.com/maps/search/?api=1&query=Dhaanish%20Ahmed%20College%20of%20Engineering%2C%20Kancheepuram%2C%20Tamil%20Nadu', TRUE);

-- Seeding Dhanalakshmi College of Engineering
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000125', 'out-kancheepuram-25', 'Dhanalakshmi College of Engineering', 'Engineering', 'Kancheepuram', 'Kancheepuram', 'Kancheepuram', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000125', 12.828906, 79.743248, 'Kancheepuram', 'https://www.google.com/maps/search/?api=1&query=Dhanalakshmi%20College%20of%20Engineering%2C%20Kancheepuram%2C%20Tamil%20Nadu', TRUE);

-- Seeding JEI Mathaajee College of Engineering
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000126', 'out-kancheepuram-26', 'JEI Mathaajee College of Engineering', 'Engineering', 'Kancheepuram', 'Kancheepuram', 'Kancheepuram', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000126', 12.864702, 79.729477, 'Kancheepuram', 'https://www.google.com/maps/search/?api=1&query=JEI%20Mathaajee%20College%20of%20Engineering%2C%20Kancheepuram%2C%20Tamil%20Nadu', TRUE);

-- Seeding Jeppiaar Institute of Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000127', 'out-kancheepuram-27', 'Jeppiaar Institute of Technology', 'Engineering', 'Kancheepuram', 'Kancheepuram', 'Kancheepuram', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000127', 12.872455, 79.691914, 'Kancheepuram', 'https://www.google.com/maps/search/?api=1&query=Jeppiaar%20Institute%20of%20Technology%2C%20Kancheepuram%2C%20Tamil%20Nadu', TRUE);

-- Seeding Kings Engineering College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000128', 'out-kancheepuram-28', 'Kings Engineering College', 'Engineering', 'Kancheepuram', 'Kancheepuram', 'Kancheepuram', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000128', 12.845036, 79.665096, 'Kancheepuram', 'https://www.google.com/maps/search/?api=1&query=Kings%20Engineering%20College%2C%20Kancheepuram%2C%20Tamil%20Nadu', TRUE);

-- Seeding Loyola Institute of Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000129', 'out-kancheepuram-29', 'Loyola Institute of Technology', 'Engineering', 'Kancheepuram', 'Kancheepuram', 'Kancheepuram', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000129', 12.807655, 79.673678, 'Kancheepuram', 'https://www.google.com/maps/search/?api=1&query=Loyola%20Institute%20of%20Technology%2C%20Kancheepuram%2C%20Tamil%20Nadu', TRUE);

-- Seeding Madha Engineering College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000130', 'out-kancheepuram-30', 'Madha Engineering College', 'Engineering', 'Kancheepuram', 'Kancheepuram', 'Kancheepuram', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000130', 12.794679, 79.70977, 'Kancheepuram', 'https://www.google.com/maps/search/?api=1&query=Madha%20Engineering%20College%2C%20Kancheepuram%2C%20Tamil%20Nadu', TRUE);

-- Seeding Madha Institute of Engineering and Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000131', 'out-kancheepuram-31', 'Madha Institute of Engineering and Technology', 'Engineering', 'Kancheepuram', 'Kancheepuram', 'Kancheepuram', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000131', 12.818038, 79.74019, 'Kancheepuram', 'https://www.google.com/maps/search/?api=1&query=Madha%20Institute%20of%20Engineering%20and%20Technology%2C%20Kancheepuram%2C%20Tamil%20Nadu', TRUE);

-- Seeding P.B. College of Engineering
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000132', 'out-kancheepuram-32', 'P.B. College of Engineering', 'Engineering', 'Kancheepuram', 'Kancheepuram', 'Kancheepuram', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000132', 12.856257, 79.736969, 'Kancheepuram', 'https://www.google.com/maps/search/?api=1&query=P.B.%20College%20of%20Engineering%2C%20Kancheepuram%2C%20Tamil%20Nadu', TRUE);

-- Seeding Pallavan College of Engineering
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000133', 'out-kancheepuram-33', 'Pallavan College of Engineering', 'Engineering', 'Kancheepuram', 'Kancheepuram', 'Kancheepuram', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000133', 12.874196, 79.703069, 'Kancheepuram', 'https://www.google.com/maps/search/?api=1&query=Pallavan%20College%20of%20Engineering%2C%20Kancheepuram%2C%20Tamil%20Nadu', TRUE);

-- Seeding Rajalakshmi Engineering College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000134', 'out-kancheepuram-34', 'Rajalakshmi Engineering College', 'Engineering', 'Kancheepuram', 'Kancheepuram', 'Kancheepuram', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000134', 12.855363, 79.669657, 'Kancheepuram', 'https://www.google.com/maps/search/?api=1&query=Rajalakshmi%20Engineering%20College%2C%20Kancheepuram%2C%20Tamil%20Nadu', TRUE);

-- Seeding Rajiv Gandhi College of Engineering
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000135', 'out-kancheepuram-35', 'Rajiv Gandhi College of Engineering', 'Engineering', 'Kancheepuram', 'Kancheepuram', 'Kancheepuram', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000135', 12.817073, 79.667452, 'Kancheepuram', 'https://www.google.com/maps/search/?api=1&query=Rajiv%20Gandhi%20College%20of%20Engineering%2C%20Kancheepuram%2C%20Tamil%20Nadu', TRUE);

-- Seeding Rrase College of Engineering
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000136', 'out-kancheepuram-36', 'Rrase College of Engineering', 'Engineering', 'Kancheepuram', 'Kancheepuram', 'Kancheepuram', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000136', 12.794529, 79.698481, 'Kancheepuram', 'https://www.google.com/maps/search/?api=1&query=Rrase%20College%20of%20Engineering%2C%20Kancheepuram%2C%20Tamil%20Nadu', TRUE);

-- Seeding Saveetha Engineering College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000137', 'out-kancheepuram-37', 'Saveetha Engineering College', 'Engineering', 'Sriperumbudur', 'Sriperumbudur', 'Saveetha Nagar, Kanchipuram-Chennai Road, Sriperumbudur, Tamil Nadu 602105', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000137', 12.808458, 79.734217, 'Saveetha Nagar, Kanchipuram-Chennai Road, Sriperumbudur, Tamil Nadu 602105', 'https://www.google.com/maps/search/?api=1&query=Saveetha%20Engineering%20College%2C%20Kancheepuram%2C%20Tamil%20Nadu', TRUE);

-- Seeding Sri Krishna Engineering College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000138', 'out-kancheepuram-38', 'Sri Krishna Engineering College', 'Engineering', 'Kancheepuram', 'Kancheepuram', 'Kancheepuram', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000138', 12.846055, 79.741803, 'Kancheepuram', 'https://www.google.com/maps/search/?api=1&query=Sri%20Krishna%20Engineering%20College%2C%20Kancheepuram%2C%20Tamil%20Nadu', TRUE);

-- Seeding Sri Krishna Institute of Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000139', 'out-kancheepuram-39', 'Sri Krishna Institute of Technology', 'Engineering', 'Kancheepuram', 'Kancheepuram', 'Kancheepuram', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000139', 12.872752, 79.714266, 'Kancheepuram', 'https://www.google.com/maps/search/?api=1&query=Sri%20Krishna%20Institute%20of%20Technology%2C%20Kancheepuram%2C%20Tamil%20Nadu', TRUE);

-- Seeding Sri Muthukumaran Institute of Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000140', 'out-kancheepuram-40', 'Sri Muthukumaran Institute of Technology', 'Engineering', 'Chikkarayapuram', 'Chikkarayapuram', 'Mangadu Road, Chikkarayapuram, Tamil Nadu 600069', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000140', 12.864005, 79.676922, 'Mangadu Road, Chikkarayapuram, Tamil Nadu 600069', 'https://www.google.com/maps/search/?api=1&query=Sri%20Muthukumaran%20Institute%20of%20Technology%2C%20Kancheepuram%2C%20Tamil%20Nadu', TRUE);

-- Seeding Sri Sai Ram Institute of Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000141', 'out-kancheepuram-41', 'Sri Sai Ram Institute of Technology', 'Engineering', 'Kancheepuram', 'Kancheepuram', 'Kancheepuram', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000141', 12.827855, 79.664106, 'Kancheepuram', 'https://www.google.com/maps/search/?api=1&query=Sri%20Sai%20Ram%20Institute%20of%20Technology%2C%20Kancheepuram%2C%20Tamil%20Nadu', TRUE);

-- Seeding Sri Sai Ram Engineering College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000142', 'out-kancheepuram-42', 'Sri Sai Ram Engineering College', 'Engineering', 'Kancheepuram', 'Kancheepuram', 'Kancheepuram', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000142', 12.797539, 79.687601, 'Kancheepuram', 'https://www.google.com/maps/search/?api=1&query=Sri%20Sai%20Ram%20Engineering%20College%2C%20Kancheepuram%2C%20Tamil%20Nadu', TRUE);

-- Seeding Sri Venkateswara College of Engineering
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000143', 'out-kancheepuram-43', 'Sri Venkateswara College of Engineering', 'Engineering', 'Kancheepuram', 'Kancheepuram', 'Kancheepuram', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000143', 12.800929, 79.725805, 'Kancheepuram', 'https://www.google.com/maps/search/?api=1&query=Sri%20Venkateswara%20College%20of%20Engineering%2C%20Kancheepuram%2C%20Tamil%20Nadu', TRUE);

-- Seeding Sri Venkateswaraa College of Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000144', 'out-kancheepuram-44', 'Sri Venkateswaraa College of Technology', 'Engineering', 'Kancheepuram', 'Kancheepuram', 'Kancheepuram', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000144', 12.834908, 79.743594, 'Kancheepuram', 'https://www.google.com/maps/search/?api=1&query=Sri%20Venkateswaraa%20College%20of%20Technology%2C%20Kancheepuram%2C%20Tamil%20Nadu', TRUE);

-- Seeding St. Joseph College of Engineering
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000145', 'out-kancheepuram-45', 'St. Joseph College of Engineering', 'Engineering', 'Kancheepuram/Chennai region', 'Kancheepuram/Chennai region', 'Kancheepuram/Chennai region, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000145', 12.868236, 79.724613, 'Kancheepuram/Chennai region, Tamil Nadu', 'https://www.google.com/maps/search/?api=1&query=St.%20Joseph%20College%20of%20Engineering%2C%20Kancheepuram%2C%20Tamil%20Nadu', TRUE);

-- Seeding Thirumalai Engineering College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000146', 'out-kancheepuram-46', 'Thirumalai Engineering College', 'Engineering', 'Kancheepuram', 'Kancheepuram', 'Kancheepuram', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000146', 12.870272, 79.686313, 'Kancheepuram', 'https://www.google.com/maps/search/?api=1&query=Thirumalai%20Engineering%20College%2C%20Kancheepuram%2C%20Tamil%20Nadu', TRUE);

-- Seeding Aalim Muhammed Salegh College of Engineering
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000147', 'out-tiruvallur-47', 'Aalim Muhammed Salegh College of Engineering', 'Engineering', 'Tiruvallur', 'Tiruvallur', 'Tiruvallur', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000147', 13.146643, 79.867607, 'Tiruvallur', 'https://www.google.com/maps/search/?api=1&query=Aalim%20Muhammed%20Salegh%20College%20of%20Engineering%2C%20Tiruvallur%2C%20Tamil%20Nadu', TRUE);

-- Seeding Alpha College of Engineering
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000148', 'out-tiruvallur-48', 'Alpha College of Engineering', 'Engineering', 'Tiruvallur', 'Tiruvallur', 'Tiruvallur', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000148', 13.11097, 79.881694, 'Tiruvallur', 'https://www.google.com/maps/search/?api=1&query=Alpha%20College%20of%20Engineering%2C%20Tiruvallur%2C%20Tamil%20Nadu', TRUE);

-- Seeding Easwari Engineering College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000149', 'out-tiruvallur-49', 'Easwari Engineering College', 'Engineering', 'Chennai region', 'Chennai region', 'Chennai region, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000149', 13.10355, 79.919324, 'Chennai region, Tamil Nadu', 'https://www.google.com/maps/search/?api=1&query=Easwari%20Engineering%20College%2C%20Tiruvallur%2C%20Tamil%20Nadu', TRUE);

-- Seeding G.R.T. Institute of Engineering and Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000150', 'out-tiruvallur-50', 'G.R.T. Institute of Engineering and Technology', 'Engineering', 'Tiruvallur', 'Tiruvallur', 'Tiruvallur', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000150', 13.131205, 79.945899, 'Tiruvallur', 'https://www.google.com/maps/search/?api=1&query=G.R.T.%20Institute%20of%20Engineering%20and%20Technology%2C%20Tiruvallur%2C%20Tamil%20Nadu', TRUE);

-- Seeding Indira Institute of Engineering and Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000151', 'out-tiruvallur-51', 'Indira Institute of Engineering and Technology', 'Engineering', 'Tiruvallur', 'Tiruvallur', 'Tiruvallur', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000151', 13.168509, 79.936986, 'Tiruvallur', 'https://www.google.com/maps/search/?api=1&query=Indira%20Institute%20of%20Engineering%20and%20Technology%2C%20Tiruvallur%2C%20Tamil%20Nadu', TRUE);

-- Seeding J N N Institute of Engineering
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000152', 'out-tiruvallur-52', 'J N N Institute of Engineering', 'Engineering', 'Tiruvallur', 'Tiruvallur', 'Tiruvallur', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000152', 13.181165, 79.90078, 'Tiruvallur', 'https://www.google.com/maps/search/?api=1&query=J%20N%20N%20Institute%20of%20Engineering%2C%20Tiruvallur%2C%20Tamil%20Nadu', TRUE);

-- Seeding Jaya Engineering College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000153', 'out-tiruvallur-53', 'Jaya Engineering College', 'Engineering', 'Tiruvallur', 'Tiruvallur', 'Tiruvallur', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000153', 13.157537, 79.870569, 'Tiruvallur', 'https://www.google.com/maps/search/?api=1&query=Jaya%20Engineering%20College%2C%20Tiruvallur%2C%20Tamil%20Nadu', TRUE);

-- Seeding Jaya Institute of Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000154', 'out-tiruvallur-54', 'Jaya Institute of Technology', 'Engineering', 'Tiruvallur', 'Tiruvallur', 'Tiruvallur', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000154', 13.119348, 79.874128, 'Tiruvallur', 'https://www.google.com/maps/search/?api=1&query=Jaya%20Institute%20of%20Technology%2C%20Tiruvallur%2C%20Tamil%20Nadu', TRUE);

-- Seeding Jaya College of Engineering and Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000155', 'out-tiruvallur-55', 'Jaya College of Engineering and Technology', 'Engineering', 'Tiruvallur', 'Tiruvallur', 'Tiruvallur', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000155', 13.10171, 79.908185, 'Tiruvallur', 'https://www.google.com/maps/search/?api=1&query=Jaya%20College%20of%20Engineering%20and%20Technology%2C%20Tiruvallur%2C%20Tamil%20Nadu', TRUE);

-- Seeding Jaya Sakthi Engineering College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000156', 'out-tiruvallur-56', 'Jaya Sakthi Engineering College', 'Engineering', 'Tiruvallur', 'Tiruvallur', 'Tiruvallur', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000156', 13.120838, 79.941429, 'Tiruvallur', 'https://www.google.com/maps/search/?api=1&query=Jaya%20Sakthi%20Engineering%20College%2C%20Tiruvallur%2C%20Tamil%20Nadu', TRUE);

-- Seeding Panimalar Engineering College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000157', 'out-tiruvallur-57', 'Panimalar Engineering College', 'Engineering', 'Poonamallee', 'Poonamallee', 'Bangalore Trunk Road, Varadharajapuram, Poonamallee, Tamil Nadu 600123', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000157', 13.159147, 79.943295, 'Bangalore Trunk Road, Varadharajapuram, Poonamallee, Tamil Nadu 600123', 'https://www.google.com/maps/search/?api=1&query=Panimalar%20Engineering%20College%2C%20Tiruvallur%2C%20Tamil%20Nadu', TRUE);

-- Seeding PMR Engineering College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000158', 'out-tiruvallur-58', 'PMR Engineering College', 'Engineering', 'Tiruvallur', 'Tiruvallur', 'Tiruvallur', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000158', 13.181415, 79.912067, 'Tiruvallur', 'https://www.google.com/maps/search/?api=1&query=PMR%20Engineering%20College%2C%20Tiruvallur%2C%20Tamil%20Nadu', TRUE);

-- Seeding Prathyusha Engineering College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000159', 'out-tiruvallur-59', 'Prathyusha Engineering College', 'Engineering', 'Tiruvallur', 'Tiruvallur', 'Tiruvallur', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000159', 13.16717, 79.876457, 'Tiruvallur', 'https://www.google.com/maps/search/?api=1&query=Prathyusha%20Engineering%20College%2C%20Tiruvallur%2C%20Tamil%20Nadu', TRUE);

-- Seeding R.M.D. Engineering College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000160', 'out-tiruvallur-60', 'R.M.D. Engineering College', 'Engineering', 'Tiruvallur', 'Tiruvallur', 'Tiruvallur', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000160', 13.129508, 79.869203, 'Tiruvallur', 'https://www.google.com/maps/search/?api=1&query=R.M.D.%20Engineering%20College%2C%20Tiruvallur%2C%20Tamil%20Nadu', TRUE);

-- Seeding R.M.K. College of Engineering and Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000161', 'out-tiruvallur-61', 'R.M.K. College of Engineering and Technology', 'Engineering', 'Tiruvallur', 'Tiruvallur', 'Tiruvallur', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000161', 13.103055, 79.896976, 'Tiruvallur', 'https://www.google.com/maps/search/?api=1&query=R.M.K.%20College%20of%20Engineering%20and%20Technology%2C%20Tiruvallur%2C%20Tamil%20Nadu', TRUE);

-- Seeding R.M.K. Engineering College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000162', 'out-tiruvallur-62', 'R.M.K. Engineering College', 'Engineering', 'Tiruvallur', 'Tiruvallur', 'Tiruvallur', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000162', 13.112133, 79.93424, 'Tiruvallur', 'https://www.google.com/maps/search/?api=1&query=R.M.K.%20Engineering%20College%2C%20Tiruvallur%2C%20Tamil%20Nadu', TRUE);

-- Seeding Rajalakshmi Institute of Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000163', 'out-tiruvallur-63', 'Rajalakshmi Institute of Technology', 'Engineering', 'Tiruvallur', 'Tiruvallur', 'Tiruvallur', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000163', 13.148394, 79.946736, 'Tiruvallur', 'https://www.google.com/maps/search/?api=1&query=Rajalakshmi%20Institute%20of%20Technology%2C%20Tiruvallur%2C%20Tamil%20Nadu', TRUE);

-- Seeding S.A. Engineering College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000164', 'out-tiruvallur-64', 'S.A. Engineering College', 'Engineering', 'Veeraraghavapuram', 'Veeraraghavapuram', 'Poonamallee-Avadi Road, Veeraraghavapuram, Tamil Nadu 600077', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000164', 13.178501, 79.922974, 'Poonamallee-Avadi Road, Veeraraghavapuram, Tamil Nadu 600077', 'https://www.google.com/maps/search/?api=1&query=S.A.%20Engineering%20College%2C%20Tiruvallur%2C%20Tamil%20Nadu', TRUE);

-- Seeding S.K.R. Engineering College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000165', 'out-tiruvallur-65', 'S.K.R. Engineering College', 'Engineering', 'Tiruvallur', 'Tiruvallur', 'Tiruvallur', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000165', 13.174773, 79.884802, 'Tiruvallur', 'https://www.google.com/maps/search/?api=1&query=S.K.R.%20Engineering%20College%2C%20Tiruvallur%2C%20Tamil%20Nadu', TRUE);

-- Seeding Sams College of Engineering and Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000166', 'out-tiruvallur-66', 'Sams College of Engineering and Technology', 'Engineering', 'Tiruvallur', 'Tiruvallur', 'Tiruvallur', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000166', 13.140638, 79.867314, 'Tiruvallur', 'https://www.google.com/maps/search/?api=1&query=Sams%20College%20of%20Engineering%20and%20Technology%2C%20Tiruvallur%2C%20Tamil%20Nadu', TRUE);

-- Seeding Sree Sastha Institute of Engineering and Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000167', 'out-tiruvallur-67', 'Sree Sastha Institute of Engineering and Technology', 'Engineering', 'Tiruvallur', 'Tiruvallur', 'Tiruvallur', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000167', 13.107479, 79.886589, 'Tiruvallur', 'https://www.google.com/maps/search/?api=1&query=Sree%20Sastha%20Institute%20of%20Engineering%20and%20Technology%2C%20Tiruvallur%2C%20Tamil%20Nadu', TRUE);

-- Seeding Sri Venkateswara College of Engineering and Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000168', 'out-tiruvallur-68', 'Sri Venkateswara College of Engineering and Technology', 'Engineering', 'Tiruvallur', 'Tiruvallur', 'Tiruvallur', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000168', 13.105783, 79.924906, 'Tiruvallur', 'https://www.google.com/maps/search/?api=1&query=Sri%20Venkateswara%20College%20of%20Engineering%20and%20Technology%2C%20Tiruvallur%2C%20Tamil%20Nadu', TRUE);

-- Seeding Sri Venkateswara Institute of Science and Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000169', 'out-tiruvallur-69', 'Sri Venkateswara Institute of Science and Technology', 'Engineering', 'Tiruvallur', 'Tiruvallur', 'Tiruvallur', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000169', 13.137109, 79.947036, 'Tiruvallur', 'https://www.google.com/maps/search/?api=1&query=Sri%20Venkateswara%20Institute%20of%20Science%20and%20Technology%2C%20Tiruvallur%2C%20Tamil%20Nadu', TRUE);

-- Seeding Sriram Engineering College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000170', 'out-tiruvallur-70', 'Sriram Engineering College', 'Engineering', 'Tiruvallur', 'Tiruvallur', 'Tiruvallur', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000170', 13.172656, 79.932633, 'Tiruvallur', 'https://www.google.com/maps/search/?api=1&query=Sriram%20Engineering%20College%2C%20Tiruvallur%2C%20Tamil%20Nadu', TRUE);

-- Seeding Sri Jayaram Institute of Engineering and Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000171', 'out-tiruvallur-71', 'Sri Jayaram Institute of Engineering and Technology', 'Engineering', 'Tiruvallur', 'Tiruvallur', 'Tiruvallur', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000171', 13.179742, 79.894939, 'Tiruvallur', 'https://www.google.com/maps/search/?api=1&query=Sri%20Jayaram%20Institute%20of%20Engineering%20and%20Technology%2C%20Tiruvallur%2C%20Tamil%20Nadu', TRUE);

-- Seeding St. Peter's College of Engineering and Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000172', 'out-tiruvallur-72', 'St. Peter''s College of Engineering and Technology', 'Engineering', 'Tiruvallur', 'Tiruvallur', 'Tiruvallur', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000172', 13.151853, 79.86861, 'Tiruvallur', 'https://www.google.com/maps/search/?api=1&query=St.%20Peter%E2%80%99s%20College%20of%20Engineering%20and%20Technology%2C%20Tiruvallur%2C%20Tamil%20Nadu', TRUE);

-- Seeding T.J.S. Engineering College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000173', 'out-tiruvallur-73', 'T.J.S. Engineering College', 'Engineering', 'Tiruvallur', 'Tiruvallur', 'Tiruvallur', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000173', 13.114629, 79.877852, 'Tiruvallur', 'https://www.google.com/maps/search/?api=1&query=T.J.S.%20Engineering%20College%2C%20Tiruvallur%2C%20Tamil%20Nadu', TRUE);

-- Seeding Vel Tech High Tech Dr. Rangarajan Dr. Sakunthala Engineering College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000174', 'out-tiruvallur-74', 'Vel Tech High Tech Dr. Rangarajan Dr. Sakunthala Engineering College', 'Engineering', 'Tiruvallur', 'Tiruvallur', 'Tiruvallur', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000174', 13.102294, 79.914169, 'Tiruvallur', 'https://www.google.com/maps/search/?api=1&query=Vel%20Tech%20High%20Tech%20Dr.%20Rangarajan%20Dr.%20Sakunthala%20Engineering%20College%2C%20Tiruvallur%2C%20Tamil%20Nadu', TRUE);

-- Seeding Vel Tech Multi Tech Dr. Rangarajan Dr. Sakunthala Engineering College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000175', 'out-tiruvallur-75', 'Vel Tech Multi Tech Dr. Rangarajan Dr. Sakunthala Engineering College', 'Engineering', 'Tiruvallur', 'Tiruvallur', 'Tiruvallur', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000175', 13.126189, 79.94417, 'Tiruvallur', 'https://www.google.com/maps/search/?api=1&query=Vel%20Tech%20Multi%20Tech%20Dr.%20Rangarajan%20Dr.%20Sakunthala%20Engineering%20College%2C%20Tiruvallur%2C%20Tamil%20Nadu', TRUE);

-- Seeding Velammal Engineering College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000176', 'out-tiruvallur-76', 'Velammal Engineering College', 'Engineering', 'Tiruvallur', 'Tiruvallur', 'Tiruvallur', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000176', 13.164344, 79.940273, 'Tiruvallur', 'https://www.google.com/maps/search/?api=1&query=Velammal%20Engineering%20College%2C%20Tiruvallur%2C%20Tamil%20Nadu', TRUE);

-- Seeding Ganadipathy Tulsi's Jain Engineering College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000177', 'out-vellore-77', 'Ganadipathy Tulsi''s Jain Engineering College', 'Engineering', 'Vellore', 'Vellore', 'Vellore', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000177', 12.956481, 79.131261, 'Vellore', 'https://www.google.com/maps/search/?api=1&query=Ganadipathy%20Tulsi%E2%80%99s%20Jain%20Engineering%20College%2C%20Vellore%2C%20Tamil%20Nadu', TRUE);

-- Seeding Kingston Engineering College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000178', 'out-vellore-78', 'Kingston Engineering College', 'Engineering', 'Vellore', 'Vellore', 'Vellore', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000178', 12.937059, 79.098188, 'Vellore', 'https://www.google.com/maps/search/?api=1&query=Kingston%20Engineering%20College%2C%20Vellore%2C%20Tamil%20Nadu', TRUE);

-- Seeding Sree Krishna College of Engineering
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000179', 'out-vellore-79', 'Sree Krishna College of Engineering', 'Engineering', 'Vellore', 'Vellore', 'Vellore', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000179', 12.898735, 79.096661, 'Vellore', 'https://www.google.com/maps/search/?api=1&query=Sree%20Krishna%20College%20of%20Engineering%2C%20Vellore%2C%20Tamil%20Nadu', TRUE);

-- Seeding Sri Nandhanam College of Engineering and Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000180', 'out-vellore-80', 'Sri Nandhanam College of Engineering and Technology', 'Engineering', 'Vellore', 'Vellore', 'Vellore', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000180', 12.876744, 79.128085, 'Vellore', 'https://www.google.com/maps/search/?api=1&query=Sri%20Nandhanam%20College%20of%20Engineering%20and%20Technology%2C%20Vellore%2C%20Tamil%20Nadu', TRUE);

-- Seeding Thanthai Periyar Government Institute of Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000181', 'out-vellore-81', 'Thanthai Periyar Government Institute of Technology', 'Engineering', 'Vellore', 'Vellore', 'Vellore', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000181', 12.891304, 79.163567, 'Vellore', 'https://www.google.com/maps/search/?api=1&query=Thanthai%20Periyar%20Government%20Institute%20of%20Technology%2C%20Vellore%2C%20Tamil%20Nadu', TRUE);

-- Seeding A V S Engineering College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000182', 'out-salem-82', 'A V S Engineering College', 'Engineering', 'Salem', 'Salem', 'Salem', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000182', 11.676829, 78.183987, 'Salem', 'https://www.google.com/maps/search/?api=1&query=A%20V%20S%20Engineering%20College%2C%20Salem%2C%20Tamil%20Nadu', TRUE);

-- Seeding AVS College of Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000183', 'out-salem-83', 'AVS College of Technology', 'Engineering', 'Salem', 'Salem', 'Salem', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000183', 11.703035, 78.155982, 'Salem', 'https://www.google.com/maps/search/?api=1&query=AVS%20College%20of%20Technology%2C%20Salem%2C%20Tamil%20Nadu', TRUE);

-- Seeding Annapoorana Engineering College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000184', 'out-salem-84', 'Annapoorana Engineering College', 'Engineering', 'Salem', 'Salem', 'Salem', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000184', 11.693628, 78.118799, 'Salem', 'https://www.google.com/maps/search/?api=1&query=Annapoorana%20Engineering%20College%2C%20Salem%2C%20Tamil%20Nadu', TRUE);

-- Seeding Bharathiyar Institute of Engineering for Women
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000185', 'out-salem-85', 'Bharathiyar Institute of Engineering for Women', 'Engineering', 'Salem', 'Salem', 'Salem', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000185', 11.657257, 78.106625, 'Salem', 'https://www.google.com/maps/search/?api=1&query=Bharathiyar%20Institute%20of%20Engineering%20for%20Women%2C%20Salem%2C%20Tamil%20Nadu', TRUE);

-- Seeding Dhirajlal Gandhi College of Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000186', 'out-salem-86', 'Dhirajlal Gandhi College of Technology', 'Engineering', 'Salem', 'Salem', 'Salem', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000186', 11.627362, 78.130652, 'Salem', 'https://www.google.com/maps/search/?api=1&query=Dhirajlal%20Gandhi%20College%20of%20Technology%2C%20Salem%2C%20Tamil%20Nadu', TRUE);

-- Seeding Ganesh College of Engineering
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000187', 'out-salem-87', 'Ganesh College of Engineering', 'Engineering', 'Salem', 'Salem', 'Salem', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000187', 11.631427, 78.16879, 'Salem', 'https://www.google.com/maps/search/?api=1&query=Ganesh%20College%20of%20Engineering%2C%20Salem%2C%20Tamil%20Nadu', TRUE);

-- Seeding Government College of Engineering, Salem
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000188', 'out-salem-88', 'Government College of Engineering, Salem', 'Engineering', 'Salem', 'Salem', 'Salem, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000188', 11.665716, 78.185975, 'Salem, Tamil Nadu', 'https://www.google.com/maps/search/?api=1&query=Government%20College%20of%20Engineering%2C%20Salem%2C%20Salem%2C%20Tamil%20Nadu', TRUE);

-- Seeding Indian Institute of Handloom Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000189', 'out-salem-89', 'Indian Institute of Handloom Technology', 'Engineering', 'Salem', 'Salem', 'Salem', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000189', 11.698703, 78.166407, 'Salem', 'https://www.google.com/maps/search/?api=1&query=Indian%20Institute%20of%20Handloom%20Technology%2C%20Salem%2C%20Tamil%20Nadu', TRUE);

-- Seeding Knowledge Institute of Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000190', 'out-salem-90', 'Knowledge Institute of Technology', 'Engineering', 'Salem', 'Salem', 'Salem', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000190', 11.70006, 78.128077, 'Salem', 'https://www.google.com/maps/search/?api=1&query=Knowledge%20Institute%20of%20Technology%2C%20Salem%2C%20Tamil%20Nadu', TRUE);

-- Seeding Mahendra College of Engineering
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000191', 'out-salem-91', 'Mahendra College of Engineering', 'Engineering', 'Salem', 'Salem', 'Salem', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000191', 11.66854, 78.106225, 'Salem', 'https://www.google.com/maps/search/?api=1&query=Mahendra%20College%20of%20Engineering%2C%20Salem%2C%20Tamil%20Nadu', TRUE);

-- Seeding R P Sarathy Institute of Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000192', 'out-salem-92', 'R P Sarathy Institute of Technology', 'Engineering', 'Salem', 'Salem', 'Salem', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000192', 11.633121, 78.120942, 'Salem', 'https://www.google.com/maps/search/?api=1&query=R%20P%20Sarathy%20Institute%20of%20Technology%2C%20Salem%2C%20Tamil%20Nadu', TRUE);

-- Seeding Salem College of Engineering and Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000193', 'out-salem-93', 'Salem College of Engineering and Technology', 'Engineering', 'Salem', 'Salem', 'Salem', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000193', 11.626369, 78.158697, 'Salem', 'https://www.google.com/maps/search/?api=1&query=Salem%20College%20of%20Engineering%20and%20Technology%2C%20Salem%2C%20Tamil%20Nadu', TRUE);

-- Seeding Shree Sathyam College of Engineering and Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000194', 'out-salem-94', 'Shree Sathyam College of Engineering and Technology', 'Engineering', 'Salem', 'Salem', 'Salem', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000194', 11.65449, 78.184778, 'Salem', 'https://www.google.com/maps/search/?api=1&query=Shree%20Sathyam%20College%20of%20Engineering%20and%20Technology%2C%20Salem%2C%20Tamil%20Nadu', TRUE);

-- Seeding Sona College of Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000195', 'out-salem-95', 'Sona College of Technology', 'Engineering', 'Salem', 'Salem', 'Junction Main Road, Salem, Tamil Nadu 636005', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000195', 11.69163, 78.175207, 'Junction Main Road, Salem, Tamil Nadu 636005', 'https://www.google.com/maps/search/?api=1&query=Sona%20College%20of%20Technology%2C%20Salem%2C%20Tamil%20Nadu', TRUE);

-- Seeding Sri Shanmugha College of Engineering and Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000196', 'out-salem-96', 'Sri Shanmugha College of Engineering and Technology', 'Engineering', 'Salem', 'Salem', 'Salem', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000196', 11.703644, 78.138783, 'Salem', 'https://www.google.com/maps/search/?api=1&query=Sri%20Shanmugha%20College%20of%20Engineering%20and%20Technology%2C%20Salem%2C%20Tamil%20Nadu', TRUE);

-- Seeding Tagore Institute of Engineering and Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000197', 'out-salem-97', 'Tagore Institute of Engineering and Technology', 'Engineering', 'Salem', 'Salem', 'Salem', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000197', 11.679484, 78.108994, 'Salem', 'https://www.google.com/maps/search/?api=1&query=Tagore%20Institute%20of%20Engineering%20and%20Technology%2C%20Salem%2C%20Tamil%20Nadu', TRUE);

-- Seeding The Kavery Engineering College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000198', 'out-salem-98', 'The Kavery Engineering College', 'Engineering', 'Salem', 'Salem', 'Salem', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000198', 11.641365, 78.113228, 'Salem', 'https://www.google.com/maps/search/?api=1&query=The%20Kavery%20Engineering%20College%2C%20Salem%2C%20Tamil%20Nadu', TRUE);

-- Seeding V S A Group of Institutions
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000199', 'out-salem-99', 'V S A Group of Institutions', 'Engineering', 'Salem', 'Salem', 'Salem', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000199', 11.624332, 78.147593, 'Salem', 'https://www.google.com/maps/search/?api=1&query=V%20S%20A%20Group%20of%20Institutions%2C%20Salem%2C%20Tamil%20Nadu', TRUE);

-- Seeding Vasavi Vidya Trust Group of Institutions
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000200', 'out-salem-100', 'Vasavi Vidya Trust Group of Institutions', 'Engineering', 'Salem', 'Salem', 'Salem', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000200', 11.644045, 78.180493, 'Salem', 'https://www.google.com/maps/search/?api=1&query=Vasavi%20Vidya%20Trust%20Group%20of%20Institutions%2C%20Salem%2C%20Tamil%20Nadu', TRUE);

-- Seeding Government College of Engineering, Dharmapuri
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000201', 'out-dharmapuri-101', 'Government College of Engineering, Dharmapuri', 'Engineering', 'Dharmapuri', 'Dharmapuri', 'Dharmapuri', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000201', 12.145881, 78.19358, 'Dharmapuri', 'https://www.google.com/maps/search/?api=1&query=Government%20College%20of%20Engineering%2C%20Dharmapuri%2C%20Dharmapuri%2C%20Tamil%20Nadu', TRUE);

-- Seeding Jayam College of Engineering and Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000202', 'out-dharmapuri-102', 'Jayam College of Engineering and Technology', 'Engineering', 'Dharmapuri', 'Dharmapuri', 'Dharmapuri', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000202', 12.167593, 78.161963, 'Dharmapuri', 'https://www.google.com/maps/search/?api=1&query=Jayam%20College%20of%20Engineering%20and%20Technology%2C%20Dharmapuri%2C%20Tamil%20Nadu', TRUE);

-- Seeding Shreenivasa Engineering College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000203', 'out-dharmapuri-103', 'Shreenivasa Engineering College', 'Engineering', 'Dharmapuri', 'Dharmapuri', 'Dharmapuri', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000203', 12.15272, 78.126611, 'Dharmapuri', 'https://www.google.com/maps/search/?api=1&query=Shreenivasa%20Engineering%20College%2C%20Dharmapuri%2C%20Tamil%20Nadu', TRUE);

-- Seeding Adhiyamaan College of Engineering
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000204', 'out-krishnagiri-104', 'Adhiyamaan College of Engineering', 'Engineering', 'Hosur/Krishnagiri region', 'Hosur/Krishnagiri region', 'Hosur/Krishnagiri region, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000204', 12.505735, 78.175825, 'Hosur/Krishnagiri region, Tamil Nadu', 'https://www.google.com/maps/search/?api=1&query=Adhiyamaan%20College%20of%20Engineering%2C%20Krishnagiri%2C%20Tamil%20Nadu', TRUE);

-- Seeding Government College of Engineering, Bargur
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000205', 'out-krishnagiri-105', 'Government College of Engineering, Bargur', 'Engineering', 'Bargur', 'Bargur', 'Bargur, Krishnagiri', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000205', 12.479779, 78.204062, 'Bargur, Krishnagiri', 'https://www.google.com/maps/search/?api=1&query=Government%20College%20of%20Engineering%2C%20Bargur%2C%20Krishnagiri%2C%20Tamil%20Nadu', TRUE);

-- Seeding Bannari Amman Institute of Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000206', 'out-erode-106', 'Bannari Amman Institute of Technology', 'Engineering', 'Sathyamangalam', 'Sathyamangalam', 'Sathyamangalam, Erode', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000206', 11.311914, 77.744659, 'Sathyamangalam, Erode', 'https://www.google.com/maps/search/?api=1&query=Bannari%20Amman%20Institute%20of%20Technology%2C%20Erode%2C%20Tamil%20Nadu', TRUE);

-- Seeding Builders Engineering College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000207', 'out-erode-107', 'Builders Engineering College', 'Engineering', 'Erode', 'Erode', 'Erode', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000207', 11.348391, 77.756511, 'Erode', 'https://www.google.com/maps/search/?api=1&query=Builders%20Engineering%20College%2C%20Erode%2C%20Tamil%20Nadu', TRUE);

-- Seeding Erode Sengunthar Engineering College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000208', 'out-erode-108', 'Erode Sengunthar Engineering College', 'Engineering', 'Erode', 'Erode', 'Erode', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000208', 11.378073, 77.73222, 'Erode', 'https://www.google.com/maps/search/?api=1&query=Erode%20Sengunthar%20Engineering%20College%2C%20Erode%2C%20Tamil%20Nadu', TRUE);

-- Seeding Government College of Engineering, Erode
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000209', 'out-erode-109', 'Government College of Engineering, Erode', 'Engineering', 'Erode', 'Erode', 'Erode', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000209', 11.37367, 77.69412, 'Erode', 'https://www.google.com/maps/search/?api=1&query=Government%20College%20of%20Engineering%2C%20Erode%2C%20Erode%2C%20Tamil%20Nadu', TRUE);

-- Seeding Kongu Engineering College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000210', 'out-erode-110', 'Kongu Engineering College', 'Engineering', 'Perundurai', 'Perundurai', 'Perundurai, Erode', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000210', 11.33923, 77.677239, 'Perundurai, Erode', 'https://www.google.com/maps/search/?api=1&query=Kongu%20Engineering%20College%2C%20Erode%2C%20Tamil%20Nadu', TRUE);

-- Seeding Nandha Engineering College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000211', 'out-erode-111', 'Nandha Engineering College', 'Engineering', 'Erode', 'Erode', 'Erode', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000211', 11.306418, 77.697098, 'Erode', 'https://www.google.com/maps/search/?api=1&query=Nandha%20Engineering%20College%2C%20Erode%2C%20Tamil%20Nadu', TRUE);

-- Seeding Nandha College of Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000212', 'out-erode-112', 'Nandha College of Technology', 'Engineering', 'Erode', 'Erode', 'Erode', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000212', 11.3054, 77.735439, 'Erode', 'https://www.google.com/maps/search/?api=1&query=Nandha%20College%20of%20Technology%2C%20Erode%2C%20Tamil%20Nadu', TRUE);

-- Seeding Velalar College of Engineering and Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000213', 'out-erode-113', 'Velalar College of Engineering and Technology', 'Engineering', 'Erode', 'Erode', 'Erode', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000213', 11.337113, 77.757011, 'Erode', 'https://www.google.com/maps/search/?api=1&query=Velalar%20College%20of%20Engineering%20and%20Technology%2C%20Erode%2C%20Tamil%20Nadu', TRUE);

-- Seeding Adithya Institute of Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000214', 'out-coimbatore-114', 'Adithya Institute of Technology', 'Engineering', 'Coimbatore', 'Coimbatore', 'Coimbatore', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000214', 11.048199, 76.980581, 'Coimbatore', 'https://www.google.com/maps/search/?api=1&query=Adithya%20Institute%20of%20Technology%2C%20Coimbatore%2C%20Tamil%20Nadu', TRUE);

-- Seeding Akshaya College of Engineering and Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000215', 'out-coimbatore-115', 'Akshaya College of Engineering and Technology', 'Engineering', 'Coimbatore', 'Coimbatore', 'Coimbatore', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000215', 11.054617, 76.942768, 'Coimbatore', 'https://www.google.com/maps/search/?api=1&query=Akshaya%20College%20of%20Engineering%20and%20Technology%2C%20Coimbatore%2C%20Tamil%20Nadu', TRUE);

-- Seeding Arjun College of Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000216', 'out-coimbatore-116', 'Arjun College of Technology', 'Engineering', 'Coimbatore', 'Coimbatore', 'Coimbatore', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000216', 11.026266, 76.916936, 'Coimbatore', 'https://www.google.com/maps/search/?api=1&query=Arjun%20College%20of%20Technology%2C%20Coimbatore%2C%20Tamil%20Nadu', TRUE);

-- Seeding Asian College of Engineering and Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000217', 'out-coimbatore-117', 'Asian College of Engineering and Technology', 'Engineering', 'Coimbatore', 'Coimbatore', 'Coimbatore', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000217', 10.989212, 76.926836, 'Coimbatore', 'https://www.google.com/maps/search/?api=1&query=Asian%20College%20of%20Engineering%20and%20Technology%2C%20Coimbatore%2C%20Tamil%20Nadu', TRUE);

-- Seeding C.M.S. College of Engineering and Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000218', 'out-coimbatore-118', 'C.M.S. College of Engineering and Technology', 'Engineering', 'Coimbatore', 'Coimbatore', 'Coimbatore', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000218', 10.977522, 76.963365, 'Coimbatore', 'https://www.google.com/maps/search/?api=1&query=C.M.S.%20College%20of%20Engineering%20and%20Technology%2C%20Coimbatore%2C%20Tamil%20Nadu', TRUE);

-- Seeding Christ The King Engineering College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000219', 'out-coimbatore-119', 'Christ The King Engineering College', 'Engineering', 'Coimbatore', 'Coimbatore', 'Coimbatore', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000219', 11.001944, 76.992939, 'Coimbatore', 'https://www.google.com/maps/search/?api=1&query=Christ%20The%20King%20Engineering%20College%2C%20Coimbatore%2C%20Tamil%20Nadu', TRUE);

-- Seeding Coimbatore Institute of Engineering and Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000220', 'out-coimbatore-120', 'Coimbatore Institute of Engineering and Technology', 'Engineering', 'Coimbatore', 'Coimbatore', 'Coimbatore', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000220', 11.040024, 76.988367, 'Coimbatore', 'https://www.google.com/maps/search/?api=1&query=Coimbatore%20Institute%20of%20Engineering%20and%20Technology%2C%20Coimbatore%2C%20Tamil%20Nadu', TRUE);

-- Seeding Coimbatore Institute of Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000221', 'out-coimbatore-121', 'Coimbatore Institute of Technology', 'Engineering', 'Coimbatore', 'Coimbatore', 'Coimbatore, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000221', 11.056753, 76.953853, 'Coimbatore, Tamil Nadu', 'https://www.google.com/maps/search/?api=1&query=Coimbatore%20Institute%20of%20Technology%2C%20Coimbatore%2C%20Tamil%20Nadu', TRUE);

-- Seeding Dhanalakshmi Srinivasan College of Engineering
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000222', 'out-coimbatore-122', 'Dhanalakshmi Srinivasan College of Engineering', 'Engineering', 'Coimbatore', 'Coimbatore', 'Coimbatore', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000222', 11.036749, 76.921129, 'Coimbatore', 'https://www.google.com/maps/search/?api=1&query=Dhanalakshmi%20Srinivasan%20College%20of%20Engineering%2C%20Coimbatore%2C%20Tamil%20Nadu', TRUE);

-- Seeding Dhaanish Ahmed Institute of Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000223', 'out-coimbatore-123', 'Dhaanish Ahmed Institute of Technology', 'Engineering', 'Coimbatore', 'Coimbatore', 'Coimbatore', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000223', 10.998404, 76.920281, 'Coimbatore', 'https://www.google.com/maps/search/?api=1&query=Dhaanish%20Ahmed%20Institute%20of%20Technology%2C%20Coimbatore%2C%20Tamil%20Nadu', TRUE);

-- Seeding Dr. Mahalingam College of Engineering and Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000224', 'out-coimbatore-124', 'Dr. Mahalingam College of Engineering and Technology', 'Engineering', 'Pollachi region', 'Pollachi region', 'Pollachi region, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000224', 10.976973, 76.952089, 'Pollachi region, Tamil Nadu', 'https://www.google.com/maps/search/?api=1&query=Dr.%20Mahalingam%20College%20of%20Engineering%20and%20Technology%2C%20Coimbatore%2C%20Tamil%20Nadu', TRUE);

-- Seeding Dr. N.G.P. Institute of Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000225', 'out-coimbatore-125', 'Dr. N.G.P. Institute of Technology', 'Engineering', 'Coimbatore', 'Coimbatore', 'Coimbatore', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000225', 10.992158, 76.987309, 'Coimbatore', 'https://www.google.com/maps/search/?api=1&query=Dr.%20N.G.P.%20Institute%20of%20Technology%2C%20Coimbatore%2C%20Tamil%20Nadu', TRUE);

-- Seeding Easa College of Engineering and Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000226', 'out-coimbatore-126', 'Easa College of Engineering and Technology', 'Engineering', 'Coimbatore', 'Coimbatore', 'Coimbatore', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000226', 11.03, 76.993559, 'Coimbatore', 'https://www.google.com/maps/search/?api=1&query=Easa%20College%20of%20Engineering%20and%20Technology%2C%20Coimbatore%2C%20Tamil%20Nadu', TRUE);

-- Seeding Government College of Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000227', 'out-coimbatore-127', 'Government College of Technology', 'Engineering', 'Coimbatore', 'Coimbatore', 'Coimbatore, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000227', 11.055705, 76.965094, 'Coimbatore, Tamil Nadu', 'https://www.google.com/maps/search/?api=1&query=Government%20College%20of%20Technology%2C%20Coimbatore%2C%20Tamil%20Nadu', TRUE);

-- Seeding Hindusthan College of Engineering and Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000228', 'out-coimbatore-128', 'Hindusthan College of Engineering and Technology', 'Engineering', 'Coimbatore', 'Coimbatore', 'Coimbatore', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000228', 11.045642, 76.928084, 'Coimbatore', 'https://www.google.com/maps/search/?api=1&query=Hindusthan%20College%20of%20Engineering%20and%20Technology%2C%20Coimbatore%2C%20Tamil%20Nadu', TRUE);

-- Seeding Hindusthan Institute of Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000229', 'out-coimbatore-129', 'Hindusthan Institute of Technology', 'Engineering', 'Coimbatore', 'Coimbatore', 'Coimbatore', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000229', 11.009061, 76.916556, 'Coimbatore', 'https://www.google.com/maps/search/?api=1&query=Hindusthan%20Institute%20of%20Technology%2C%20Coimbatore%2C%20Tamil%20Nadu', TRUE);

-- Seeding INFO Institute of Engineering
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000230', 'out-coimbatore-130', 'INFO Institute of Engineering', 'Engineering', 'Coimbatore', 'Coimbatore', 'Coimbatore', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000230', 10.979596, 76.941108, 'Coimbatore', 'https://www.google.com/maps/search/?api=1&query=INFO%20Institute%20of%20Engineering%2C%20Coimbatore%2C%20Tamil%20Nadu', TRUE);

-- Seeding JCT College of Engineering and Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000231', 'out-coimbatore-131', 'JCT College of Engineering and Technology', 'Engineering', 'Coimbatore', 'Coimbatore', 'Coimbatore', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000231', 10.984336, 76.979168, 'Coimbatore', 'https://www.google.com/maps/search/?api=1&query=JCT%20College%20of%20Engineering%20and%20Technology%2C%20Coimbatore%2C%20Tamil%20Nadu', TRUE);

-- Seeding Jansons Institute of Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000232', 'out-coimbatore-132', 'Jansons Institute of Technology', 'Engineering', 'Coimbatore', 'Coimbatore', 'Coimbatore', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000232', 11.018923, 76.995744, 'Coimbatore', 'https://www.google.com/maps/search/?api=1&query=Jansons%20Institute%20of%20Technology%2C%20Coimbatore%2C%20Tamil%20Nadu', TRUE);

-- Seeding K.P.R. Institute of Engineering and Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000233', 'out-coimbatore-133', 'K.P.R. Institute of Engineering and Technology', 'Engineering', 'Arasur', 'Arasur', 'Arasur, Coimbatore 641407', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000233', 11.051559, 76.975595, 'Arasur, Coimbatore 641407', 'https://www.google.com/maps/search/?api=1&query=K.P.R.%20Institute%20of%20Engineering%20and%20Technology%2C%20Coimbatore%2C%20Tamil%20Nadu', TRUE);

-- Seeding KIT - Kalaignarkarunanidhi Institute of Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000234', 'out-coimbatore-134', 'KIT - Kalaignarkarunanidhi Institute of Technology', 'Engineering', 'Coimbatore', 'Coimbatore', 'Coimbatore', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000234', 11.052237, 76.937247, 'Coimbatore', 'https://www.google.com/maps/search/?api=1&query=KIT%20%E2%80%93%20Kalaignarkarunanidhi%20Institute%20of%20Technology%2C%20Coimbatore%2C%20Tamil%20Nadu', TRUE);

-- Seeding Karpagam College of Engineering
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000235', 'out-coimbatore-135', 'Karpagam College of Engineering', 'Engineering', 'Coimbatore', 'Coimbatore', 'Coimbatore', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000235', 11.020335, 76.915956, 'Coimbatore', 'https://www.google.com/maps/search/?api=1&query=Karpagam%20College%20of%20Engineering%2C%20Coimbatore%2C%20Tamil%20Nadu', TRUE);

-- Seeding Karpagam Institute of Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000236', 'out-coimbatore-136', 'Karpagam Institute of Technology', 'Engineering', 'Coimbatore', 'Coimbatore', 'Coimbatore', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000236', 10.985183, 76.931298, 'Coimbatore', 'https://www.google.com/maps/search/?api=1&query=Karpagam%20Institute%20of%20Technology%2C%20Coimbatore%2C%20Tamil%20Nadu', TRUE);

-- Seeding Kathir College of Engineering
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000237', 'out-coimbatore-137', 'Kathir College of Engineering', 'Engineering', 'Coimbatore', 'Coimbatore', 'Coimbatore', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000237', 10.979099, 76.969167, 'Coimbatore', 'https://www.google.com/maps/search/?api=1&query=Kathir%20College%20of%20Engineering%2C%20Coimbatore%2C%20Tamil%20Nadu', TRUE);

-- Seeding KGISL Institute of Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000238', 'out-coimbatore-138', 'KGISL Institute of Technology', 'Engineering', 'Coimbatore', 'Coimbatore', 'Coimbatore', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000238', 11.007678, 76.994746, 'Coimbatore', 'https://www.google.com/maps/search/?api=1&query=KGISL%20Institute%20of%20Technology%2C%20Coimbatore%2C%20Tamil%20Nadu', TRUE);

-- Seeding Kumaraguru College of Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000239', 'out-coimbatore-139', 'Kumaraguru College of Technology', 'Engineering', 'Coimbatore', 'Coimbatore', 'Athipalayam Road, Chinnavedampatti, Coimbatore, Tamil Nadu 641035', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000239', 11.044643, 76.984519, 'Athipalayam Road, Chinnavedampatti, Coimbatore, Tamil Nadu 641035', 'https://www.google.com/maps/search/?api=1&query=Kumaraguru%20College%20of%20Technology%2C%20Coimbatore%2C%20Tamil%20Nadu', TRUE);

-- Seeding Rathinam Technical Campus
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000240', 'out-coimbatore-140', 'Rathinam Technical Campus', 'Engineering', 'Coimbatore', 'Coimbatore', 'Rathinam Techzone, Pollachi Road, Eachanari, Coimbatore, Tamil Nadu 641021', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000240', 11.05601, 76.947887, 'Rathinam Techzone, Pollachi Road, Eachanari, Coimbatore, Tamil Nadu 641021', 'https://www.google.com/maps/search/?api=1&query=Rathinam%20Technical%20Campus%2C%20Coimbatore%2C%20Tamil%20Nadu', TRUE);

-- Seeding Sri Krishna College of Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000241', 'out-coimbatore-141', 'Sri Krishna College of Technology', 'Engineering', 'Coimbatore', 'Coimbatore', 'Coimbatore', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000241', 11.031327, 76.918531, 'Coimbatore', 'https://www.google.com/maps/search/?api=1&query=Sri%20Krishna%20College%20of%20Technology%2C%20Coimbatore%2C%20Tamil%20Nadu', TRUE);

-- Seeding Sri Ramakrishna Engineering College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000242', 'out-coimbatore-142', 'Sri Ramakrishna Engineering College', 'Engineering', 'Coimbatore', 'Coimbatore', 'Vattamalaipalayam, N.G. Colony Post, Coimbatore, Tamil Nadu 641022', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000242', 10.993288, 76.92344, 'Vattamalaipalayam, N.G. Colony Post, Coimbatore, Tamil Nadu 641022', 'https://www.google.com/maps/search/?api=1&query=Sri%20Ramakrishna%20Engineering%20College%2C%20Coimbatore%2C%20Tamil%20Nadu', TRUE);

-- Seeding Sri Ramakrishna Institute of Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000243', 'out-coimbatore-143', 'Sri Ramakrishna Institute of Technology', 'Engineering', 'Coimbatore', 'Coimbatore', 'Coimbatore', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000243', 10.976866, 76.9581, 'Coimbatore', 'https://www.google.com/maps/search/?api=1&query=Sri%20Ramakrishna%20Institute%20of%20Technology%2C%20Coimbatore%2C%20Tamil%20Nadu', TRUE);

-- Seeding Sri Ranganathar Institute of Engineering and Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000244', 'out-coimbatore-144', 'Sri Ranganathar Institute of Engineering and Technology', 'Engineering', 'Coimbatore', 'Coimbatore', 'Coimbatore', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000244', 10.997159, 76.990646, 'Coimbatore', 'https://www.google.com/maps/search/?api=1&query=Sri%20Ranganathar%20Institute%20of%20Engineering%20and%20Technology%2C%20Coimbatore%2C%20Tamil%20Nadu', TRUE);

-- Seeding Sri Sai Ranganathan Engineering College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000245', 'out-coimbatore-145', 'Sri Sai Ranganathan Engineering College', 'Engineering', 'Coimbatore', 'Coimbatore', 'Coimbatore', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000245', 11.03551, 76.991155, 'Coimbatore', 'https://www.google.com/maps/search/?api=1&query=Sri%20Sai%20Ranganathan%20Engineering%20College%2C%20Coimbatore%2C%20Tamil%20Nadu', TRUE);

-- Seeding Sri Shakthi Institute of Engineering and Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000246', 'out-coimbatore-146', 'Sri Shakthi Institute of Engineering and Technology', 'Engineering', 'Coimbatore', 'Coimbatore', 'Coimbatore', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000246', 11.056659, 76.959158, 'Coimbatore', 'https://www.google.com/maps/search/?api=1&query=Sri%20Shakthi%20Institute%20of%20Engineering%20and%20Technology%2C%20Coimbatore%2C%20Tamil%20Nadu', TRUE);

-- Seeding Tamilnadu College of Engineering
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000247', 'out-coimbatore-147', 'Tamilnadu College of Engineering', 'Engineering', 'Coimbatore', 'Coimbatore', 'Coimbatore', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000247', 11.041162, 76.924075, 'Coimbatore', 'https://www.google.com/maps/search/?api=1&query=Tamilnadu%20College%20of%20Engineering%2C%20Coimbatore%2C%20Tamil%20Nadu', TRUE);

-- Seeding United Institute of Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000248', 'out-coimbatore-148', 'United Institute of Technology', 'Engineering', 'Coimbatore', 'Coimbatore', 'Coimbatore', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000248', 11.003267, 76.918159, 'Coimbatore', 'https://www.google.com/maps/search/?api=1&query=United%20Institute%20of%20Technology%2C%20Coimbatore%2C%20Tamil%20Nadu', TRUE);

-- Seeding V.S.B. College of Engineering Technical Campus
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000249', 'out-coimbatore-149', 'V.S.B. College of Engineering Technical Campus', 'Engineering', 'Coimbatore', 'Coimbatore', 'Coimbatore', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000249', 10.977814, 76.94685, 'Coimbatore', 'https://www.google.com/maps/search/?api=1&query=V.S.B.%20College%20of%20Engineering%20Technical%20Campus%2C%20Coimbatore%2C%20Tamil%20Nadu', TRUE);

-- Seeding Vishnu Lakshmi College of Engineering and Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000250', 'out-coimbatore-150', 'Vishnu Lakshmi College of Engineering and Technology', 'Engineering', 'Coimbatore', 'Coimbatore', 'Coimbatore', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000250', 10.988205, 76.98377, 'Coimbatore', 'https://www.google.com/maps/search/?api=1&query=Vishnu%20Lakshmi%20College%20of%20Engineering%20and%20Technology%2C%20Coimbatore%2C%20Tamil%20Nadu', TRUE);

-- Seeding Angel College of Engineering and Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000251', 'out-tiruppur-151', 'Angel College of Engineering and Technology', 'Engineering', 'Tiruppur', 'Tiruppur', 'Tiruppur', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000251', 11.116586, 77.380274, 'Tiruppur', 'https://www.google.com/maps/search/?api=1&query=Angel%20College%20of%20Engineering%20and%20Technology%2C%20Tiruppur%2C%20Tamil%20Nadu', TRUE);

-- Seeding J.K.K. Munirajah College of Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000252', 'out-tiruppur-152', 'J.K.K. Munirajah College of Technology', 'Engineering', 'Tiruppur region', 'Tiruppur region', 'Tiruppur region, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000252', 11.145833, 77.355462, 'Tiruppur region, Tamil Nadu', 'https://www.google.com/maps/search/?api=1&query=J.K.K.%20Munirajah%20College%20of%20Technology%2C%20Tiruppur%2C%20Tamil%20Nadu', TRUE);

-- Seeding Chettinad College of Engineering and Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000253', 'out-karur-153', 'Chettinad College of Engineering and Technology', 'Engineering', 'Karur', 'Karur', 'Karur', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000253', 10.992356, 78.052945, 'Karur', 'https://www.google.com/maps/search/?api=1&query=Chettinad%20College%20of%20Engineering%20and%20Technology%2C%20Karur%2C%20Tamil%20Nadu', TRUE);

-- Seeding M. Kumarasamy College of Engineering
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000254', 'out-karur-154', 'M. Kumarasamy College of Engineering', 'Engineering', 'Karur', 'Karur', 'Karur', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000254', 10.957623, 78.036677, 'Karur', 'https://www.google.com/maps/search/?api=1&query=M.%20Kumarasamy%20College%20of%20Engineering%2C%20Karur%2C%20Tamil%20Nadu', TRUE);

-- Seeding V.S.B. Engineering College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000255', 'out-karur-155', 'V.S.B. Engineering College', 'Engineering', 'Karur', 'Karur', 'Karur', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000255', 10.925168, 78.057114, 'Karur', 'https://www.google.com/maps/search/?api=1&query=V.S.B.%20Engineering%20College%2C%20Karur%2C%20Tamil%20Nadu', TRUE);

-- Seeding CARE College of Engineering
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000256', 'out-tiruchirappalli-156', 'CARE College of Engineering', 'Engineering', 'Tiruchirappalli', 'Tiruchirappalli', 'Tiruchirappalli', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000256', 10.755229, 78.723566, 'Tiruchirappalli', 'https://www.google.com/maps/search/?api=1&query=CARE%20College%20of%20Engineering%2C%20Tiruchirappalli%2C%20Tamil%20Nadu', TRUE);

-- Seeding Government College of Engineering, Srirangam
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000257', 'out-tiruchirappalli-157', 'Government College of Engineering, Srirangam', 'Engineering', 'Tiruchirappalli', 'Tiruchirappalli', 'Srirangam, Tiruchirappalli, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000257', 10.787318, 78.744573, 'Srirangam, Tiruchirappalli, Tamil Nadu', 'https://www.google.com/maps/search/?api=1&query=Government%20College%20of%20Engineering%2C%20Srirangam%2C%20Tiruchirappalli%2C%20Tamil%20Nadu', TRUE);

-- Seeding Imayam College of Engineering
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000258', 'out-tiruchirappalli-158', 'Imayam College of Engineering', 'Engineering', 'Tiruchirappalli', 'Tiruchirappalli', 'Tiruchirappalli', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000258', 10.822333, 78.728921, 'Tiruchirappalli', 'https://www.google.com/maps/search/?api=1&query=Imayam%20College%20of%20Engineering%2C%20Tiruchirappalli%2C%20Tamil%20Nadu', TRUE);

-- Seeding Indra Ganesan College of Engineering
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000259', 'out-tiruchirappalli-159', 'Indra Ganesan College of Engineering', 'Engineering', 'Tiruchirappalli', 'Tiruchirappalli', 'Tiruchirappalli', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000259', 10.828081, 78.691, 'Tiruchirappalli', 'https://www.google.com/maps/search/?api=1&query=Indra%20Ganesan%20College%20of%20Engineering%2C%20Tiruchirappalli%2C%20Tamil%20Nadu', TRUE);

-- Seeding J.J. College of Engineering and Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000260', 'out-tiruchirappalli-160', 'J.J. College of Engineering and Technology', 'Engineering', 'Tiruchirappalli', 'Tiruchirappalli', 'Tiruchirappalli', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000260', 10.799277, 78.665675, 'Tiruchirappalli', 'https://www.google.com/maps/search/?api=1&query=J.J.%20College%20of%20Engineering%20and%20Technology%2C%20Tiruchirappalli%2C%20Tamil%20Nadu', TRUE);

-- Seeding Jayaram College of Engineering and Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000261', 'out-tiruchirappalli-161', 'Jayaram College of Engineering and Technology', 'Engineering', 'Tiruchirappalli', 'Tiruchirappalli', 'Tiruchirappalli', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000261', 10.762404, 78.676229, 'Tiruchirappalli', 'https://www.google.com/maps/search/?api=1&query=Jayaram%20College%20of%20Engineering%20and%20Technology%2C%20Tiruchirappalli%2C%20Tamil%20Nadu', TRUE);

-- Seeding K. Ramakrishnan College of Engineering
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000262', 'out-tiruchirappalli-162', 'K. Ramakrishnan College of Engineering', 'Engineering', 'Tiruchirappalli', 'Tiruchirappalli', 'Tiruchirappalli', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000262', 10.751362, 78.712959, 'Tiruchirappalli', 'https://www.google.com/maps/search/?api=1&query=K.%20Ramakrishnan%20College%20of%20Engineering%2C%20Tiruchirappalli%2C%20Tamil%20Nadu', TRUE);

-- Seeding K. Ramakrishnan College of Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000263', 'out-tiruchirappalli-163', 'K. Ramakrishnan College of Technology', 'Engineering', 'Tiruchirappalli', 'Tiruchirappalli', 'Tiruchirappalli', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000263', 10.776304, 78.742096, 'Tiruchirappalli', 'https://www.google.com/maps/search/?api=1&query=K.%20Ramakrishnan%20College%20of%20Technology%2C%20Tiruchirappalli%2C%20Tamil%20Nadu', TRUE);

-- Seeding Kongunadu College of Engineering and Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000264', 'out-tiruchirappalli-164', 'Kongunadu College of Engineering and Technology', 'Engineering', 'Tiruchirappalli', 'Tiruchirappalli', 'Tiruchirappalli', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000264', 10.814297, 78.736851, 'Tiruchirappalli', 'https://www.google.com/maps/search/?api=1&query=Kongunadu%20College%20of%20Engineering%20and%20Technology%2C%20Tiruchirappalli%2C%20Tamil%20Nadu', TRUE);

-- Seeding Kurinji College of Engineering and Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000265', 'out-tiruchirappalli-165', 'Kurinji College of Engineering and Technology', 'Engineering', 'Tiruchirappalli', 'Tiruchirappalli', 'Tiruchirappalli', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000265', 10.830412, 78.702047, 'Tiruchirappalli', 'https://www.google.com/maps/search/?api=1&query=Kurinji%20College%20of%20Engineering%20and%20Technology%2C%20Tiruchirappalli%2C%20Tamil%20Nadu', TRUE);

-- Seeding M.A.M. College of Engineering
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000266', 'out-tiruchirappalli-166', 'M.A.M. College of Engineering', 'Engineering', 'Tiruchirappalli', 'Tiruchirappalli', 'Tiruchirappalli', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000266', 10.809832, 78.669682, 'Tiruchirappalli', 'https://www.google.com/maps/search/?api=1&query=M.A.M.%20College%20of%20Engineering%2C%20Tiruchirappalli%2C%20Tamil%20Nadu', TRUE);

-- Seeding M.A.M. College of Engineering and Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000267', 'out-tiruchirappalli-167', 'M.A.M. College of Engineering and Technology', 'Engineering', 'Tiruchirappalli', 'Tiruchirappalli', 'Tiruchirappalli', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000267', 10.771478, 78.669512, 'Tiruchirappalli', 'https://www.google.com/maps/search/?api=1&query=M.A.M.%20College%20of%20Engineering%20and%20Technology%2C%20Tiruchirappalli%2C%20Tamil%20Nadu', TRUE);

-- Seeding M.I.E.T. Engineering College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000268', 'out-tiruchirappalli-168', 'M.I.E.T. Engineering College', 'Engineering', 'Tiruchirappalli', 'Tiruchirappalli', 'Tiruchirappalli', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000268', 10.750613, 78.701695, 'Tiruchirappalli', 'https://www.google.com/maps/search/?api=1&query=M.I.E.T.%20Engineering%20College%2C%20Tiruchirappalli%2C%20Tamil%20Nadu', TRUE);

-- Seeding Mahalakshmi Engineering College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000269', 'out-tiruchirappalli-169', 'Mahalakshmi Engineering College', 'Engineering', 'Tiruchirappalli', 'Tiruchirappalli', 'Tiruchirappalli', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000269', 10.76642, 78.73664, 'Tiruchirappalli', 'https://www.google.com/maps/search/?api=1&query=Mahalakshmi%20Engineering%20College%2C%20Tiruchirappalli%2C%20Tamil%20Nadu', TRUE);

-- Seeding OASYS Institute of Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000270', 'out-tiruchirappalli-170', 'OASYS Institute of Technology', 'Engineering', 'Tiruchirappalli', 'Tiruchirappalli', 'Tiruchirappalli', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000270', 10.804366, 78.74222, 'Tiruchirappalli', 'https://www.google.com/maps/search/?api=1&query=OASYS%20Institute%20of%20Technology%2C%20Tiruchirappalli%2C%20Tamil%20Nadu', TRUE);

-- Seeding Oxford Engineering College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000271', 'out-tiruchirappalli-171', 'Oxford Engineering College', 'Engineering', 'Tiruchirappalli', 'Tiruchirappalli', 'Tiruchirappalli', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000271', 10.829564, 78.713304, 'Tiruchirappalli', 'https://www.google.com/maps/search/?api=1&query=Oxford%20Engineering%20College%2C%20Tiruchirappalli%2C%20Tamil%20Nadu', TRUE);

-- Seeding Pavendar Bharathidasan College of Engineering and Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000272', 'out-tiruchirappalli-172', 'Pavendar Bharathidasan College of Engineering and Technology', 'Engineering', 'Tiruchirappalli', 'Tiruchirappalli', 'Tiruchirappalli', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000272', 10.818846, 78.676478, 'Tiruchirappalli', 'https://www.google.com/maps/search/?api=1&query=Pavendar%20Bharathidasan%20College%20of%20Engineering%20and%20Technology%2C%20Tiruchirappalli%2C%20Tamil%20Nadu', TRUE);

-- Seeding Saranathan College of Engineering
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000273', 'out-tiruchirappalli-173', 'Saranathan College of Engineering', 'Engineering', 'Tiruchirappalli', 'Tiruchirappalli', 'Tiruchirappalli', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000273', 10.782068, 78.665599, 'Tiruchirappalli', 'https://www.google.com/maps/search/?api=1&query=Saranathan%20College%20of%20Engineering%2C%20Tiruchirappalli%2C%20Tamil%20Nadu', TRUE);

-- Seeding Shivani Engineering College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000274', 'out-tiruchirappalli-174', 'Shivani Engineering College', 'Engineering', 'Tiruchirappalli', 'Tiruchirappalli', 'Tiruchirappalli', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000274', 10.753042, 78.690669, 'Tiruchirappalli', 'https://www.google.com/maps/search/?api=1&query=Shivani%20Engineering%20College%2C%20Tiruchirappalli%2C%20Tamil%20Nadu', TRUE);

-- Seeding Shri Angalamman College of Engineering and Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000275', 'out-tiruchirappalli-175', 'Shri Angalamman College of Engineering and Technology', 'Engineering', 'Tiruchirappalli', 'Tiruchirappalli', 'Tiruchirappalli', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000275', 10.758455, 78.728639, 'Tiruchirappalli', 'https://www.google.com/maps/search/?api=1&query=Shri%20Angalamman%20College%20of%20Engineering%20and%20Technology%2C%20Tiruchirappalli%2C%20Tamil%20Nadu', TRUE);

-- Seeding SRM TRP Engineering College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000276', 'out-tiruchirappalli-176', 'SRM TRP Engineering College', 'Engineering', 'Tiruchirappalli', 'Tiruchirappalli', 'Tiruchirappalli', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000276', 10.79333, 78.7446, 'Tiruchirappalli', 'https://www.google.com/maps/search/?api=1&query=SRM%20TRP%20Engineering%20College%2C%20Tiruchirappalli%2C%20Tamil%20Nadu', TRUE);

-- Seeding Trichy Engineering College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000277', 'out-tiruchirappalli-177', 'Trichy Engineering College', 'Engineering', 'Tiruchirappalli', 'Tiruchirappalli', 'Tiruchirappalli', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000277', 10.825604, 78.723876, 'Tiruchirappalli', 'https://www.google.com/maps/search/?api=1&query=Trichy%20Engineering%20College%2C%20Tiruchirappalli%2C%20Tamil%20Nadu', TRUE);

-- Seeding Vetri Vinayaha College of Engineering and Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000278', 'out-tiruchirappalli-178', 'Vetri Vinayaha College of Engineering and Technology', 'Engineering', 'Tiruchirappalli', 'Tiruchirappalli', 'Tiruchirappalli', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000278', 10.825603, 78.685522, 'Tiruchirappalli', 'https://www.google.com/maps/search/?api=1&query=Vetri%20Vinayaha%20College%20of%20Engineering%20and%20Technology%2C%20Tiruchirappalli%2C%20Tamil%20Nadu', TRUE);

-- Seeding Dhanalakshmi Srinivasan Engineering College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000279', 'out-perambalur-179', 'Dhanalakshmi Srinivasan Engineering College', 'Engineering', 'Perambalur', 'Perambalur', 'Perambalur', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000279', 11.237029, 78.8421, 'Perambalur', 'https://www.google.com/maps/search/?api=1&query=Dhanalakshmi%20Srinivasan%20Engineering%20College%2C%20Perambalur%2C%20Tamil%20Nadu', TRUE);

-- Seeding Roever Engineering College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000280', 'out-perambalur-180', 'Roever Engineering College', 'Engineering', 'Perambalur', 'Perambalur', 'Perambalur', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000280', 11.202154, 78.858062, 'Perambalur', 'https://www.google.com/maps/search/?api=1&query=Roever%20Engineering%20College%2C%20Perambalur%2C%20Tamil%20Nadu', TRUE);

-- Seeding Current affiliated engineering institutions
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000281', 'out-ariyalur-181', 'Current affiliated engineering institutions', 'Engineering', 'Ariyalur', 'Ariyalur', 'Ariyalur', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000281', 11.102642, 79.092632, 'Ariyalur', 'https://www.google.com/maps/search/?api=1&query=Current%20affiliated%20engineering%20institutions%2C%20Ariyalur%2C%20Tamil%20Nadu', TRUE);

-- Seeding Government College of Engineering, Thanjavur
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000282', 'out-thanjavur-182', 'Government College of Engineering, Thanjavur', 'Engineering', 'Thanjavur', 'Thanjavur', 'Thanjavur', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000282', 10.778569, 79.176901, 'Thanjavur', 'https://www.google.com/maps/search/?api=1&query=Government%20College%20of%20Engineering%2C%20Thanjavur%2C%20Thanjavur%2C%20Tamil%20Nadu', TRUE);

-- Seeding Periyar Maniammai Institute of Science and Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000283', 'out-thanjavur-183', 'Periyar Maniammai Institute of Science and Technology', 'Engineering', 'Vallam', 'Vallam', 'Vallam, Thanjavur', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000283', 10.815347, 79.166021, 'Vallam, Thanjavur', 'https://www.google.com/maps/search/?api=1&query=Periyar%20Maniammai%20Institute%20of%20Science%20and%20Technology%2C%20Thanjavur%2C%20Tamil%20Nadu', TRUE);

-- Seeding Ponnaiyah Ramajayam Institute of Science and Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000284', 'out-thanjavur-184', 'Ponnaiyah Ramajayam Institute of Science and Technology', 'Engineering', 'Thanjavur', 'Thanjavur', 'Thanjavur', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000284', 10.826063, 79.129195, 'Thanjavur', 'https://www.google.com/maps/search/?api=1&query=Ponnaiyah%20Ramajayam%20Institute%20of%20Science%20and%20Technology%2C%20Thanjavur%2C%20Tamil%20Nadu', TRUE);

-- Seeding SASTRA Deemed University engineering programmes
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000285', 'out-thanjavur-185', 'SASTRA Deemed University engineering programmes', 'Engineering', 'Thanjavur', 'Thanjavur', 'Thanjavur, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000285', 10.800865, 79.10028, 'Thanjavur, Tamil Nadu', 'https://www.google.com/maps/search/?api=1&query=SASTRA%20Deemed%20University%20engineering%20programmes%2C%20Thanjavur%2C%20Tamil%20Nadu', TRUE);

-- Seeding University College of Engineering, Tiruvarur
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000286', 'out-tiruvarur-186', 'University College of Engineering, Tiruvarur', 'Engineering', 'Tiruvarur', 'Tiruvarur', 'Tiruvarur', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000286', 10.748419, 79.604161, 'Tiruvarur', 'https://www.google.com/maps/search/?api=1&query=University%20College%20of%20Engineering%2C%20Tiruvarur%2C%20Tiruvarur%2C%20Tamil%20Nadu', TRUE);

-- Seeding A.V.C. College of Engineering
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000287', 'out-mayiladuthurai-187', 'A.V.C. College of Engineering', 'Engineering', 'Mayiladuthurai', 'Mayiladuthurai', 'Mayiladuthurai', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000287', 11.061913, 79.655007, 'Mayiladuthurai', 'https://www.google.com/maps/search/?api=1&query=A.V.C.%20College%20of%20Engineering%2C%20Mayiladuthurai%2C%20Tamil%20Nadu', TRUE);

-- Seeding E.G.S. Pillay Engineering College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000288', 'out-mayiladuthurai-188', 'E.G.S. Pillay Engineering College', 'Engineering', 'Mayiladuthurai/Nagapattinam region', 'Mayiladuthurai/Nagapattinam region', 'Mayiladuthurai/Nagapattinam region, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000288', 11.082779, 79.687188, 'Mayiladuthurai/Nagapattinam region, Tamil Nadu', 'https://www.google.com/maps/search/?api=1&query=E.G.S.%20Pillay%20Engineering%20College%2C%20Mayiladuthurai%2C%20Tamil%20Nadu', TRUE);

-- Seeding Krishnasamy College of Engineering and Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000289', 'out-cuddalore-189', 'Krishnasamy College of Engineering and Technology', 'Engineering', 'Cuddalore', 'Cuddalore', 'Cuddalore', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000289', 11.767333, 79.806418, 'Cuddalore', 'https://www.google.com/maps/search/?api=1&query=Krishnasamy%20College%20of%20Engineering%20and%20Technology%2C%20Cuddalore%2C%20Tamil%20Nadu', TRUE);

-- Seeding E.S. Engineering College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000290', 'out-villupuram-190', 'E.S. Engineering College', 'Engineering', 'Villupuram', 'Villupuram', 'Villupuram', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000290', 11.980012, 79.488752, 'Villupuram', 'https://www.google.com/maps/search/?api=1&query=E.S.%20Engineering%20College%2C%20Villupuram%2C%20Tamil%20Nadu', TRUE);

-- Seeding IFET College of Engineering
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000291', 'out-villupuram-191', 'IFET College of Engineering', 'Engineering', 'Villupuram', 'Villupuram', 'Villupuram', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000291', 11.963896, 79.453948, 'Villupuram', 'https://www.google.com/maps/search/?api=1&query=IFET%20College%20of%20Engineering%2C%20Villupuram%2C%20Tamil%20Nadu', TRUE);

-- Seeding Mailam Engineering College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000292', 'out-villupuram-192', 'Mailam Engineering College', 'Engineering', 'Villupuram', 'Villupuram', 'Villupuram', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000292', 11.925902, 79.448704, 'Villupuram', 'https://www.google.com/maps/search/?api=1&query=Mailam%20Engineering%20College%2C%20Villupuram%2C%20Tamil%20Nadu', TRUE);

-- Seeding Sri Rangapoopathi College of Engineering
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000293', 'out-villupuram-193', 'Sri Rangapoopathi College of Engineering', 'Engineering', 'Villupuram', 'Villupuram', 'Villupuram', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000293', 11.900962, 79.477842, 'Villupuram', 'https://www.google.com/maps/search/?api=1&query=Sri%20Rangapoopathi%20College%20of%20Engineering%2C%20Villupuram%2C%20Tamil%20Nadu', TRUE);

-- Seeding A.K.T. Memorial College of Engineering and Technology
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000294', 'out-kallakurichi-194', 'A.K.T. Memorial College of Engineering and Technology', 'Engineering', 'Kallakurichi', 'Kallakurichi', 'Kallakurichi', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000294', 11.710005, 78.992372, 'Kallakurichi', 'https://www.google.com/maps/search/?api=1&query=A.K.T.%20Memorial%20College%20of%20Engineering%20and%20Technology%2C%20Kallakurichi%2C%20Tamil%20Nadu', TRUE);

-- Seeding Adhiparasakthi Engineering College / regional institutions
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, is_active)
VALUES ('00000000-0000-0000-0000-000000000295', 'out-kallakurichi-195', 'Adhiparasakthi Engineering College / regional institutions', 'Engineering', 'Kallakurichi region', 'Kallakurichi region', 'Kallakurichi region, Tamil Nadu', TRUE);

INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000295', 11.746878, 79.002925, 'Kallakurichi region, Tamil Nadu', 'https://www.google.com/maps/search/?api=1&query=Adhiparasakthi%20Engineering%20College%20/%20regional%20institutions%2C%20Kallakurichi%2C%20Tamil%20Nadu', TRUE);

-- ==========================================
-- Seeding Arts & Science Colleges (75 colleges)
-- =====================================================
-- Seeding St. Joseph's College (Autonomous)
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000296', 'arts-tiruchirappalli-st-josephs-college-autonomous', 'St. Joseph''s College (Autonomous)', 'Arts & Science', 'Tiruchirappalli', 'Tiruchirappalli', 'Chatram Bus Stand Road, Teppakulam, Tiruchirappalli, Tamil Nadu 620002', NULL, NULL, 'Bharathidasan University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000296', 10.83, 78.69139, 'Tiruchirappalli', 'https://www.google.com/maps/search/?api=1&query=St.%20Joseph%27s%20College%20%28Autonomous%29%2C%20Chatram%20Bus%20Stand%20Road%2C%20Teppakulam%2C%20Tiruchirappalli%2C%20Tamil%20Nadu%20620002', TRUE);

-- Seeding Government Arts and Science College, Perambalur
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000297', 'arts-perambalur-government-arts-and-science', 'Government Arts and Science College, Perambalur', 'Arts & Science', 'Perambalur', 'Perambalur', 'Thuraiyur Main Road, Kurumbalur, Perambalur, Tamil Nadu 621107', NULL, NULL, 'Bharathidasan University', 'https://salahlo.in/university/C-35876', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000297', 11.2412, 78.7845, 'Perambalur', 'https://www.google.com/maps/search/?api=1&query=Government%20Arts%20and%20Science%20College%2C%20Perambalur%2C%20Thuraiyur%20Main%20Road%2C%20Kurumbalur%2C%20Perambalur%2C%20Tamil%20Nadu%20621107', TRUE);

-- Seeding Thanthai Hans Roever College (Autonomous)
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000298', 'arts-perambalur-thanthai-hans-roever-college', 'Thanthai Hans Roever College (Autonomous)', 'Arts & Science', 'Perambalur', 'Perambalur', 'Elambalur Post, Perambalur, Tamil Nadu 621220', NULL, NULL, 'Bharathidasan University', 'https://bestcolleges.indiatoday.in/college-details/12/thanthai-hans-roever-college-autonomous', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000298', 11.2185, 78.8728, 'Perambalur', 'https://www.google.com/maps/search/?api=1&query=Thanthai%20Hans%20Roever%20College%20%28Autonomous%29%2C%20Elambalur%20Post%2C%20Perambalur%2C%20Tamil%20Nadu%20621220', TRUE);

-- Seeding Dhanalakshmi Srinivasan College of Arts & Science for Women (Autonomous)
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000299', 'arts-perambalur-dhanalakshmi-srinivasan-college-of', 'Dhanalakshmi Srinivasan College of Arts & Science for Women (Autonomous)', 'Arts & Science', 'Perambalur', 'Perambalur', 'Thuraiyur Main Road, Near New Bus Stand, Perambalur, Tamil Nadu 621212', NULL, NULL, 'Bharathidasan University', 'https://www.notopedia.com/college-details/3253/DHANALAKSHMI-SRINIVASAN-COLLEGE-OF-ARTS-&-SCIENCE-FOR-WOMEN', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000299', 11.2356, 78.8943, 'Perambalur', 'https://www.google.com/maps/search/?api=1&query=Dhanalakshmi%20Srinivasan%20College%20of%20Arts%20%26%20Science%20for%20Women%20%28Autonomous%29%2C%20Thuraiyur%20Main%20Road%2C%20Near%20New%20Bus%20Stand%2C%20Perambalur%2C%20Tamil%20Nadu%20621212', TRUE);

-- Seeding Sri Saradha College for Women
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000300', 'arts-perambalur-sri-saradha-college-for', 'Sri Saradha College for Women', 'Arts & Science', 'Perambalur', 'Perambalur', 'Sri Saradha Nagar, NH-45 Trichy-Chennai Trunk Road, Siruvachur, Perambalur, Tamil Nadu 621113', NULL, NULL, 'Bharathidasan University', 'https://www.justdial.com/Perambalur/Sri-Saradha-Womens-College-Siruvachur/0431P431STD1200540_BZDET?trkid=&term=&ncatid=10891805&area=&search=Top%20Arts%20Institutions%20:%20Arts%20Colleges%20in%20Perambalur&mncatname=Arts%20Colleges&ftterm=&csell=_cross-sell&oncatid=10106380&abd_btn=Send%20Enquiry&abd_heading=Colleges&isOpenAbd=1&bd=1&cat_b2b_flag=0&searchfrom=lst&thumbnail=', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000300', 11.2223, 78.8687, 'Perambalur', 'https://www.google.com/maps/search/?api=1&query=Sri%20Saradha%20College%20for%20Women%2C%20Sri%20Saradha%20Nagar%2C%20NH-45%20Trichy-Chennai%20Trunk%20Road%2C%20Siruvachur%2C%20Perambalur%2C%20Tamil%20Nadu%20621113', TRUE);

-- Seeding Government Arts & Science College, Veppanthattai
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000301', 'arts-perambalur-government-arts-science-college', 'Government Arts & Science College, Veppanthattai', 'Arts & Science', 'Perambalur District', 'Perambalur', 'Attur Main Road, Veppanthattai, Perambalur District, Tamil Nadu 621116', NULL, NULL, 'Bharathidasan University', 'https://perambalur.nic.in/public-utility-category/educational-institutions/', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000301', 11.3789, 78.9124, 'Perambalur District', 'https://www.google.com/maps/search/?api=1&query=Government%20Arts%20%26%20Science%20College%2C%20Veppanthattai%2C%20Attur%20Main%20Road%2C%20Veppanthattai%2C%20Perambalur%20District%2C%20Tamil%20Nadu%20621116', TRUE);

-- Seeding Annai Ayesha Arts And Science College For Women
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000302', 'arts-perambalur-annai-ayesha-arts-and', 'Annai Ayesha Arts And Science College For Women', 'Arts & Science', 'Perambalur District', 'Perambalur', 'Mettupalayam Road, Valikondapuram, Perambalur District, Tamil Nadu 621115', NULL, NULL, 'Bharathidasan University', 'https://www.justdial.com/Perambalur/Annai-Ayesha-Arts-And-Science-College-For-Women-Valikondapuram/9999P4328-4328-171204201645-T7L9_BZDET?trkid=&term=&ncatid=10891805&area=&search=Top%20Arts%20Institutions%20:%20Arts%20Colleges%20in%20Perambalur&mncatname=Arts%20Colleges&ftterm=&csell=_cross-sell&oncatid=10106380&abd_btn=Send%20Enquiry&abd_heading=Colleges&isOpenAbd=1&bd=1&cat_b2b_flag=0&searchfrom=lst&thumbnail=', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000302', 11.2194, 78.8984, 'Perambalur District', 'https://www.google.com/maps/search/?api=1&query=Annai%20Ayesha%20Arts%20And%20Science%20College%20For%20Women%2C%20Mettupalayam%20Road%2C%20Valikondapuram%2C%20Perambalur%20District%2C%20Tamil%20Nadu%20621115', TRUE);

-- Seeding Srinivasan College of Arts and Science
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000303', 'arts-perambalur-srinivasan-college-of-arts', 'Srinivasan College of Arts and Science', 'Arts & Science', 'Perambalur', 'Perambalur', 'Thuraiyur Road, Perambalur, Tamil Nadu 621212', NULL, NULL, 'Bharathidasan University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000303', 11.23507, 78.87374, 'Perambalur', 'https://www.google.com/maps/search/?api=1&query=Srinivasan%20College%20of%20Arts%20and%20Science%2C%20Thuraiyur%20Road%2C%20Perambalur%2C%20Tamil%20Nadu%20621212', TRUE);

-- Seeding Roever College of Arts and Science for Women
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000304', 'arts-perambalur-roever-college-of-arts', 'Roever College of Arts and Science for Women', 'Arts & Science', 'Perambalur', 'Perambalur', 'Roever Campus, Elambalur Road, Perambalur, Tamil Nadu 621220', NULL, NULL, 'Bharathidasan University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000304', 11.2283, 78.8817, 'Perambalur', 'https://www.google.com/maps/search/?api=1&query=Roever%20College%20of%20Arts%20and%20Science%20for%20Women%2C%20Roever%20Campus%2C%20Elambalur%20Road%2C%20Perambalur%2C%20Tamil%20Nadu%20621220', TRUE);

-- Seeding Bishop Heber College (Autonomous)
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000305', 'arts-tiruchirappalli-bishop-heber-college-autonomous', 'Bishop Heber College (Autonomous)', 'Arts & Science', 'Tiruchirappalli', 'Tiruchirappalli', 'Vayalur Road, Puthur, Tiruchirappalli, Tamil Nadu 620017', NULL, NULL, 'Bharathidasan University', 'https://www.justdial.com/Trichy/Bishop-Heber-College-Puthur/0431P431STD1300134_BZDET?trkid=&term=&ncatid=10891805&area=&search=Top%20Arts%20Institutions%20:%20Arts%20Colleges%20in%20Trichy&mncatname=Arts%20Colleges&ftterm=&csell=_cross-sell&oncatid=10106380&abd_btn=Send%20Enquiry&abd_heading=Colleges&isOpenAbd=1&bd=1&cat_b2b_flag=0&searchfrom=lst&thumbnail=', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000305', 10.814695, 78.676026, 'Tiruchirappalli', 'https://www.google.com/maps/search/?api=1&query=Bishop%20Heber%20College%20%28Autonomous%29%2C%20Vayalur%20Road%2C%20Puthur%2C%20Tiruchirappalli%2C%20Tamil%20Nadu%20620017', TRUE);

-- Seeding Jamal Mohamed College (Autonomous)
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000306', 'arts-tiruchirappalli-jamal-mohamed-college-autonomous', 'Jamal Mohamed College (Autonomous)', 'Arts & Science', 'Tiruchirappalli', 'Tiruchirappalli', 'No. 7, Race Course Road, TVS Tollgate, Kallukuzhi, Tiruchirappalli, Tamil Nadu 620020', NULL, NULL, 'Bharathidasan University', 'https://www.justdial.com/Trichy/Jamal-Mohamed-College-Kajamalai-Edamalaipatti-Pudur-Kallukuzhi/0431PX431-X431-140129140800-Q5K8_BZDET?trkid=&term=&ncatid=10891805&area=&search=Top%20Arts%20Institutions%20:%20Arts%20Colleges%20in%20Trichy&mncatname=Arts%20Colleges&ftterm=&csell=_cross-sell&oncatid=10106380&abd_btn=Send%20Enquiry&abd_heading=Colleges&isOpenAbd=1&bd=1&cat_b2b_flag=0&searchfrom=lst&thumbnail=', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000306', 10.785456, 78.695325, 'Tiruchirappalli', 'https://www.google.com/maps/search/?api=1&query=Jamal%20Mohamed%20College%20%28Autonomous%29%2C%20No.%207%2C%20Race%20Course%20Road%2C%20TVS%20Tollgate%2C%20Kallukuzhi%2C%20Tiruchirappalli%2C%20Tamil%20Nadu%20620020', TRUE);

-- Seeding National College (Autonomous)
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000307', 'arts-tiruchirappalli-national-college-autonomous', 'National College (Autonomous)', 'Arts & Science', 'Tiruchirappalli', 'Tiruchirappalli', 'Dindigul Road, Karumandapam, Tiruchirappalli, Tamil Nadu 620001', NULL, NULL, 'Bharathidasan University', 'https://www.justdial.com/Trichy/National-College-Opposite-Lic-Office-Karumandhapam-Nehru-Nagar/0431P431STD1200578_BZDET?trkid=&term=&ncatid=10891805&area=&search=Top%20Arts%20Institutions%20:%20Arts%20Colleges%20in%20Trichy&mncatname=Arts%20Colleges&ftterm=&csell=_cross-sell&oncatid=10106380&abd_btn=Send%20Enquiry&abd_heading=Colleges&isOpenAbd=1&bd=1&cat_b2b_flag=0&searchfrom=lst&thumbnail=', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000307', 10.787676, 78.669603, 'Tiruchirappalli', 'https://www.google.com/maps/search/?api=1&query=National%20College%20%28Autonomous%29%2C%20Dindigul%20Road%2C%20Karumandapam%2C%20Tiruchirappalli%2C%20Tamil%20Nadu%20620001', TRUE);

-- Seeding Holy Cross College (Autonomous)
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000308', 'arts-tiruchirappalli-holy-cross-college-autonomous', 'Holy Cross College (Autonomous)', 'Arts & Science', 'Tiruchirappalli', 'Tiruchirappalli', 'Teppakulam Post, Opposite The Chennai Silks, Rockfort, Tiruchirappalli, Tamil Nadu 620002', NULL, NULL, 'Bharathidasan University', 'https://www.justdial.com/Trichy/Holy-Cross-College-Near-Teppakulam-Opposite-Chennai-Silks-Rock-Fort/0431P431STD1300214_BZDET?trkid=&term=&ncatid=10891805&area=&search=Top%20Arts%20Institutions%20:%20Arts%20Colleges%20in%20Trichy&mncatname=Arts%20Colleges&ftterm=&csell=_cross-sell&oncatid=10106380&abd_btn=Send%20Enquiry&abd_heading=Colleges&isOpenAbd=1&bd=1&cat_b2b_flag=0&searchfrom=lst&thumbnail=', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000308', 10.824447, 78.691576, 'Tiruchirappalli', 'https://www.google.com/maps/search/?api=1&query=Holy%20Cross%20College%20%28Autonomous%29%2C%20Teppakulam%20Post%2C%20Opposite%20The%20Chennai%20Silks%2C%20Rockfort%2C%20Tiruchirappalli%2C%20Tamil%20Nadu%20620002', TRUE);

-- Seeding Periyar E.V.R. College (Autonomous)
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000309', 'arts-tiruchirappalli-periyar-evr-college-autonomous', 'Periyar E.V.R. College (Autonomous)', 'Arts & Science', 'Tiruchirappalli', 'Tiruchirappalli', 'Race Course Road, Khajamalai Colony, Tiruchirappalli, Tamil Nadu 620023', NULL, NULL, 'Bharathidasan University', 'https://www.justdial.com/Trichy/Periyar-EVR-Arts-Science-College-Kajamalai-Colony/0431PX431-X431-1234261077V9M6Z9-DC_BZDET?trkid=&term=&ncatid=10891805&area=&search=Top%20Arts%20Institutions%20:%20Arts%20Colleges%20in%20Trichy&mncatname=Arts%20Colleges&ftterm=&csell=_cross-sell&oncatid=10106380&abd_btn=Send%20Enquiry&abd_heading=Colleges&isOpenAbd=1&bd=1&cat_b2b_flag=0&searchfrom=lst&thumbnail=', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000309', 10.78453, 78.71887, 'Tiruchirappalli', 'https://www.google.com/maps/search/?api=1&query=Periyar%20E.V.R.%20College%20%28Autonomous%29%2C%20Race%20Course%20Road%2C%20Khajamalai%20Colony%2C%20Tiruchirappalli%2C%20Tamil%20Nadu%20620023', TRUE);

-- Seeding Cauvery College for Women (Autonomous)
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000310', 'arts-tiruchirappalli-cauvery-college-for-women', 'Cauvery College for Women (Autonomous)', 'Arts & Science', 'Tiruchirappalli', 'Tiruchirappalli', 'Annamalai Nagar, Woraiyur, Tiruchirappalli, Tamil Nadu 620018', NULL, NULL, 'Bharathidasan University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000310', 10.832157, 78.680938, 'Tiruchirappalli', 'https://www.google.com/maps/search/?api=1&query=Cauvery%20College%20for%20Women%20%28Autonomous%29%2C%20Annamalai%20Nagar%2C%20Woraiyur%2C%20Tiruchirappalli%2C%20Tamil%20Nadu%20620018', TRUE);

-- Seeding SRM Trichy Arts and Science College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000311', 'arts-tiruchirappalli-srm-trichy-arts-and', 'SRM Trichy Arts and Science College', 'Arts & Science', 'Tiruchirappalli', 'Tiruchirappalli', 'SRM Nagar, Trichy-Chennai Highway, Near Samayapuram, Irungalur, Tiruchirappalli, Tamil Nadu 621105', NULL, NULL, 'Bharathidasan University', 'https://www.justdial.com/Trichy/SRM-Trichy-Arts-And-Sciences-College-Srm-Nagar-Near-Samayapuram-Irungalur/0431PX431-X431-221119152716-X6A4_BZDET?trkid=&term=&ncatid=10891805&area=&search=Top%20Arts%20Institutions%20:%20Arts%20Colleges%20in%20Trichy&mncatname=Arts%20Colleges&ftterm=&csell=_cross-sell&oncatid=10106380&abd_btn=Send%20Enquiry&abd_heading=Colleges&isOpenAbd=1&bd=1&cat_b2b_flag=0&searchfrom=lst&thumbnail=', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000311', 11.00167, 78.77583, 'Tiruchirappalli', 'https://www.google.com/maps/search/?api=1&query=SRM%20Trichy%20Arts%20and%20Science%20College%2C%20SRM%20Nagar%2C%20Trichy-Chennai%20Highway%2C%20Near%20Samayapuram%2C%20Irungalur%2C%20Tiruchirappalli%2C%20Tamil%20Nadu%20621105', TRUE);

-- Seeding Srimad Andavan Arts and Science College (Autonomous)
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000312', 'arts-tiruchirappalli-srimad-andavan-arts-and', 'Srimad Andavan Arts and Science College (Autonomous)', 'Arts & Science', 'Tiruchirappalli', 'Tiruchirappalli', 'No. 7, Nelson Road, Thiruvanaikoil, Tiruchirappalli, Tamil Nadu 620005', NULL, NULL, 'Bharathidasan University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000312', 10.85721, 78.71329, 'Tiruchirappalli', 'https://www.google.com/maps/search/?api=1&query=Srimad%20Andavan%20Arts%20and%20Science%20College%20%28Autonomous%29%2C%20No.%207%2C%20Nelson%20Road%2C%20Thiruvanaikoil%2C%20Tiruchirappalli%2C%20Tamil%20Nadu%20620005', TRUE);

-- Seeding Dhanalakshmi Srinivasan College of Arts and Science
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000313', 'arts-tiruchirappalli-dhanalakshmi-srinivasan-college-of', 'Dhanalakshmi Srinivasan College of Arts and Science', 'Arts & Science', 'Tiruchirappalli', 'Tiruchirappalli', 'Trichy-Chennai Highway, Near Samayapuram Toll Plaza, Samayapuram, Tiruchirappalli, Tamil Nadu 621112', NULL, NULL, 'Bharathidasan University', 'https://www.justdial.com/Trichy/Dhanalakshmi-Srinivasan-College-Samayapuram-Toll-Plaza-Samayapuram/0431PX431-X431-260319103520-J7N5_BZDET?trkid=&term=&ncatid=10891805&area=&search=Top%20Arts%20Institutions%20:%20Arts%20Colleges%20in%20Trichy&mncatname=Arts%20Colleges&ftterm=&csell=_cross-sell&oncatid=10106380&abd_btn=Send%20Enquiry&abd_heading=Colleges&isOpenAbd=1&bd=1&cat_b2b_flag=0&searchfrom=lst&thumbnail=', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000313', 10.9785, 78.854, 'Tiruchirappalli', 'https://www.google.com/maps/search/?api=1&query=Dhanalakshmi%20Srinivasan%20College%20of%20Arts%20and%20Science%2C%20Trichy-Chennai%20Highway%2C%20Near%20Samayapuram%20Toll%20Plaza%2C%20Samayapuram%2C%20Tiruchirappalli%2C%20Tamil%20Nadu%20621112', TRUE);

-- Seeding Thiru Vi Ka Government Arts College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000314', 'arts-thiruvarur-thiru-vi-ka-government', 'Thiru Vi Ka Government Arts College', 'Arts & Science', 'Thiruvarur', 'Thiruvarur', 'Nagai Main Road, Kidarankondan, Thiruvarur, Tamil Nadu 610003', NULL, NULL, 'Bharathidasan University', 'https://www.justdial.com/Tiruvarur/Thiru-Vi-Ka-Government-Arts-College-Kidarankondan/9999P4366-4366-170411085725-W5W7_BZDET?trkid=&term=&ncatid=10891805&area=Thiruvarur&search=Top%20Arts%20Institutions%20:%20Arts%20Colleges%20in%20Thiruvarur,%20Tiruvarur&mncatname=Arts%20Colleges&ftterm=&csell=_cross-sell&oncatid=10106380&abd_btn=Send%20Enquiry&abd_heading=Colleges&isOpenAbd=1&bd=1&cat_b2b_flag=0&searchfrom=lst&thumbnail=', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000314', 10.7842, 79.6481, 'Thiruvarur', 'https://www.google.com/maps/search/?api=1&query=Thiru%20Vi%20Ka%20Government%20Arts%20College%2C%20Nagai%20Main%20Road%2C%20Kidarankondan%2C%20Thiruvarur%2C%20Tamil%20Nadu%20610003', TRUE);

-- Seeding Rabiammal Ahamed Maideen College for Women
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000315', 'arts-thiruvarur-rabiammal-ahamed-maideen-college', 'Rabiammal Ahamed Maideen College for Women', 'Arts & Science', 'Thiruvarur', 'Thiruvarur', 'Major Wallajah Road, Vasan Nagar, Thiruvarur, Tamil Nadu 610001', NULL, NULL, 'Bharathidasan University', 'https://www.justdial.com/Tiruvarur/Rabiammal-Ahamed-Maideen-College-For-Women-Vasan-Nagar/9999P4366-4366-171202193621-C8M9_BZDET?trkid=&term=&ncatid=10891805&area=Thiruvarur&search=Top%20Arts%20Institutions%20:%20Arts%20Colleges%20in%20Thiruvarur,%20Tiruvarur&mncatname=Arts%20Colleges&ftterm=&csell=_cross-sell&oncatid=10106380&abd_btn=Send%20Enquiry&abd_heading=Colleges&isOpenAbd=1&bd=1&cat_b2b_flag=0&searchfrom=lst&thumbnail=', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000315', 10.7865, 79.6295, 'Thiruvarur', 'https://www.google.com/maps/search/?api=1&query=Rabiammal%20Ahamed%20Maideen%20College%20for%20Women%2C%20Major%20Wallajah%20Road%2C%20Vasan%20Nagar%2C%20Thiruvarur%2C%20Tamil%20Nadu%20610001', TRUE);

-- Seeding Swami Dayananda College of Arts & Science
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000316', 'arts-thiruvarur-swami-dayananda-college-of', 'Swami Dayananda College of Arts & Science', 'Arts & Science', 'Thiruvarur District', 'Thiruvarur', 'Manjakudi, Kudavasal Taluk, Thiruvarur District, Tamil Nadu 612610', NULL, NULL, 'Bharathidasan University', 'https://www.justdial.com/Tiruvarur/Swami-Dayananda-College-Of-Arts-Science-Near-Kudavasal-Manjakudi/9999P4366-4366-150218120530-T3W8_BZDET?trkid=&term=&ncatid=10891805&area=Thiruvarur&search=Top%20Arts%20Institutions%20:%20Arts%20Colleges%20in%20Thiruvarur,%20Tiruvarur&mncatname=Arts%20Colleges&ftterm=&csell=_cross-sell&oncatid=10106380&abd_btn=Send%20Enquiry&abd_heading=Colleges&isOpenAbd=1&bd=1&cat_b2b_flag=0&searchfrom=lst&thumbnail=', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000316', 10.9412, 79.5245, 'Thiruvarur District', 'https://www.google.com/maps/search/?api=1&query=Swami%20Dayananda%20College%20of%20Arts%20%26%20Science%2C%20Manjakudi%2C%20Kudavasal%20Taluk%2C%20Thiruvarur%20District%2C%20Tamil%20Nadu%20612610', TRUE);

-- Seeding Central University of Tamil Nadu (CUTN)
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000317', 'arts-thiruvarur-central-university-of-tamil', 'Central University of Tamil Nadu (CUTN)', 'Arts & Science', 'Thiruvarur', 'Thiruvarur', 'Neelakudi Campus, Thanjavur Road, Kangalancherry, Thiruvarur, Tamil Nadu 610005', NULL, NULL, 'University Grants Commission (UGC)', 'https://www.justdial.com/Tiruvarur/Central-University-Of-Tamilnadu-Kangalancherry-Tiruvarur-Central-University/9999P4366-4366-130413135418-H7I9_BZDET?trkid=&term=&ncatid=10891805&area=Thiruvarur&search=Top%20Arts%20Institutions%20:%20Arts%20Colleges%20in%20Thiruvarur,%20Tiruvarur&mncatname=Arts%20Colleges&ftterm=&csell=_cross-sell&oncatid=10106380&abd_btn=Send%20Enquiry&abd_heading=Colleges&isOpenAbd=1&bd=1&cat_b2b_flag=0&searchfrom=lst&thumbnail=', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000317', 10.8125, 79.6111, 'Thiruvarur', 'https://www.google.com/maps/search/?api=1&query=Central%20University%20of%20Tamil%20Nadu%20%28CUTN%29%2C%20Neelakudi%20Campus%2C%20Thanjavur%20Road%2C%20Kangalancherry%2C%20Thiruvarur%2C%20Tamil%20Nadu%20610005', TRUE);

-- Seeding STET Women's College (Sengamala Thayaar Educational Trust)
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000318', 'arts-thiruvarur-stet-womens-college-sengamala', 'STET Women''s College (Sengamala Thayaar Educational Trust)', 'Arts & Science', 'Thiruvarur District', 'Thiruvarur', 'Main Road, Sundarakottai, Mannargudi, Thiruvarur District, Tamil Nadu 614016', NULL, NULL, 'Bharathidasan University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000318', 10.5185, 79.4623, 'Thiruvarur District', 'https://www.google.com/maps/search/?api=1&query=STET%20Women%27s%20College%20%28Sengamala%20Thayaar%20Educational%20Trust%29%2C%20Main%20Road%2C%20Sundarakottai%2C%20Mannargudi%2C%20Thiruvarur%20District%2C%20Tamil%20Nadu%20614016', TRUE);

-- Seeding Bharathidasan University Constituent Arts and Science College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000319', 'arts-thiruvarur-bharathidasan-university-constituent-arts', 'Bharathidasan University Constituent Arts and Science College', 'Arts & Science', 'Thiruvarur District', 'Thiruvarur', 'Nannilam–Tiruvarur Main Road, EG Nagar, Nannilam, Thiruvarur District, Tamil Nadu 610105', NULL, NULL, 'Bharathidasan University', 'https://www.justdial.com/Tiruvarur/Bharathidasan-University-Constituent-Arts-And-Science-College-Near-Ss-Maniyam-Nagar-Eg-Nagar-Nannilam/9999P4366-4366-220414211445-H8V8_BZDET?trkid=&term=&ncatid=10891805&area=Thiruvarur&search=Top%20Arts%20Institutions%20:%20Arts%20Colleges%20in%20Thiruvarur,%20Tiruvarur&mncatname=Arts%20Colleges&ftterm=&csell=_cross-sell&oncatid=10106380&abd_btn=Send%20Enquiry&abd_heading=Colleges&isOpenAbd=1&bd=1&cat_b2b_flag=0&searchfrom=lst&thumbnail=', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000319', 10.9854, 79.6123, 'Thiruvarur District', 'https://www.google.com/maps/search/?api=1&query=Bharathidasan%20University%20Constituent%20Arts%20and%20Science%20College%2C%20Nannilam%E2%80%93Tiruvarur%20Main%20Road%2C%20EG%20Nagar%2C%20Nannilam%2C%20Thiruvarur%20District%2C%20Tamil%20Nadu%20610105', TRUE);

-- Seeding Government Arts and Science College, Thiruthuraipoondi
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000320', 'arts-thiruvarur-government-arts-and-science', 'Government Arts and Science College, Thiruthuraipoondi', 'Arts & Science', 'Thiruvarur District', 'Thiruvarur', 'Government Hospital Campus Road, Thiruthuraipoondi, Thiruvarur District, Tamil Nadu 614713', NULL, NULL, 'Bharathidasan University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000320', 10.3541, 79.7214, 'Thiruvarur District', 'https://www.google.com/maps/search/?api=1&query=Government%20Arts%20and%20Science%20College%2C%20Thiruthuraipoondi%2C%20Government%20Hospital%20Campus%20Road%2C%20Thiruthuraipoondi%2C%20Thiruvarur%20District%2C%20Tamil%20Nadu%20614713', TRUE);

-- Seeding Global College of Arts & Science
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000321', 'arts-thiruvarur-global-college-of-arts', 'Global College of Arts & Science', 'Arts & Science', 'Thiruvarur District', 'Thiruvarur', 'No. 421, New Pavukkara Street, Thiruvarur–Thanjavur Highway, Ammaiyappan, Thiruvarur District, Tamil Nadu 613701', NULL, NULL, 'Bharathidasan University', 'https://gcoas.in/contact-us/', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000321', 10.7654, 79.5845, 'Thiruvarur District', 'https://www.google.com/maps/search/?api=1&query=Global%20College%20of%20Arts%20%26%20Science%2C%20No.%20421%2C%20New%20Pavukkara%20Street%2C%20Thiruvarur%E2%80%93Thanjavur%20Highway%2C%20Ammaiyappan%2C%20Thiruvarur%20District%2C%20Tamil%20Nadu%20613701', TRUE);

-- Seeding Netaji Subhash Chandra Bose Arts and Science College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000322', 'arts-thiruvarur-netaji-subhash-chandra-bose', 'Netaji Subhash Chandra Bose Arts and Science College', 'Arts & Science', 'Thiruvarur', 'Thiruvarur', 'Senthamangalam, Thiruvarur, Tamil Nadu 610001', NULL, NULL, 'Bharathidasan University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000322', 10.7785, 79.6284, 'Thiruvarur', 'https://www.google.com/maps/search/?api=1&query=Netaji%20Subhash%20Chandra%20Bose%20Arts%20and%20Science%20College%2C%20Senthamangalam%2C%20Thiruvarur%2C%20Tamil%20Nadu%20610001', TRUE);

-- Seeding Rajah Serfoji Government Arts College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000323', 'arts-thanjavur-rajah-serfoji-government-arts', 'Rajah Serfoji Government Arts College', 'Arts & Science', 'Thanjavur', 'Thanjavur', 'Baskara Puram, Near New Bus Stand Road, Thanjavur, Tamil Nadu 613005', NULL, NULL, 'Bharathidasan University', 'https://www.justdial.com/Thanjavur/Rajah-Serfoji-Government-College-Near-New-Bus-Stand-Road-Baskara-Puram/9999P4362-4362-170925170449-U3X7_BZDET?trkid=&term=&ncatid=10891805&area=&search=Top%20Arts%20Institutions%20:%20Arts%20Colleges%20in%20Thanjavur&mncatname=Arts%20Colleges&ftterm=&csell=_cross-sell&oncatid=10106380&abd_btn=Send%20Enquiry&abd_heading=Colleges&isOpenAbd=1&bd=1&cat_b2b_flag=0&searchfrom=lst&thumbnail=', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000323', 10.7684, 79.1245, 'Thanjavur', 'https://www.google.com/maps/search/?api=1&query=Rajah%20Serfoji%20Government%20Arts%20College%2C%20Baskara%20Puram%2C%20Near%20New%20Bus%20Stand%20Road%2C%20Thanjavur%2C%20Tamil%20Nadu%20613005', TRUE);

-- Seeding AVVM Sri Pushpam College (Autonomous)
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000324', 'arts-thanjavur-avvm-sri-pushpam-college', 'AVVM Sri Pushpam College (Autonomous)', 'Arts & Science', 'Thanjavur', 'Thanjavur', 'Thanjavur to Nagai Road, Poondi, Thanjavur, Tamil Nadu 613502', NULL, NULL, 'Bharathidasan University', 'https://www.justdial.com/Thanjavur/AVVM-Sri-Pushpam-College-Sri-Pushpam-College/9999P4362-4362-110104125914-R3X1_BZDET?trkid=&term=&ncatid=10891805&area=&search=Top%20Arts%20Institutions%20:%20Arts%20Colleges%20in%20Thanjavur&mncatname=Arts%20Colleges&ftterm=&csell=_cross-sell&oncatid=10106380&abd_btn=Send%20Enquiry&abd_heading=Colleges&isOpenAbd=1&bd=1&cat_b2b_flag=0&searchfrom=lst&thumbnail=', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000324', 10.7512, 79.2456, 'Thanjavur', 'https://www.google.com/maps/search/?api=1&query=AVVM%20Sri%20Pushpam%20College%20%28Autonomous%29%2C%20Thanjavur%20to%20Nagai%20Road%2C%20Poondi%2C%20Thanjavur%2C%20Tamil%20Nadu%20613502', TRUE);

-- Seeding Kunthavai Naacchiyaar Government Arts College for Women (Autonomous)
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000325', 'arts-thanjavur-kunthavai-naacchiyaar-government-arts', 'Kunthavai Naacchiyaar Government Arts College for Women (Autonomous)', 'Arts & Science', 'Thanjavur', 'Thanjavur', 'Medical College Road, Subbarayalu Nagar, Thanjavur, Tamil Nadu 613007', NULL, NULL, 'Bharathidasan University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000325', 10.7712, 79.1214, 'Thanjavur', 'https://www.google.com/maps/search/?api=1&query=Kunthavai%20Naacchiyaar%20Government%20Arts%20College%20for%20Women%20%28Autonomous%29%2C%20Medical%20College%20Road%2C%20Subbarayalu%20Nagar%2C%20Thanjavur%2C%20Tamil%20Nadu%20613007', TRUE);

-- Seeding Annai Vailankanni Arts and Science College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000326', 'arts-thanjavur-annai-vailankanni-arts-and', 'Annai Vailankanni Arts and Science College', 'Arts & Science', 'Thanjavur', 'Thanjavur', 'Bishop Sundaram Campus, Pudukkottai Road, Thanjavur, Tamil Nadu 613007', NULL, NULL, 'Bharathidasan University', 'https://www.justdial.com/.1.1', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000326', 10.7754, 79.1412, 'Thanjavur', 'https://www.google.com/maps/search/?api=1&query=Annai%20Vailankanni%20Arts%20and%20Science%20College%2C%20Bishop%20Sundaram%20Campus%2C%20Pudukkottai%20Road%2C%20Thanjavur%2C%20Tamil%20Nadu%20613007', TRUE);

-- Seeding Bharath College of Science and Management
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000327', 'arts-thanjavur-bharath-college-of-science', 'Bharath College of Science and Management', 'Arts & Science', 'Thanjavur', 'Thanjavur', 'Trichy Main Road, AVP Azhagammal Nagar, Near New Bus Stand, Thanjavur, Tamil Nadu 613005', NULL, NULL, 'Bharathidasan University', 'https://www.justdial.com/Thanjavur/Bharath-Group-Of-Institution-Near-Aran-Motors-Avp-Azhagammal-Nagar/9999P4362-4362-140215154615-W6S8_BZDET?trkid=&term=&ncatid=10891805&area=&search=Top%20Arts%20Institutions%20:%20Arts%20Colleges%20in%20Thanjavur&mncatname=Arts%20Colleges&ftterm=&csell=_cross-sell&oncatid=10106380&abd_btn=Send%20Enquiry&abd_heading=Colleges&isOpenAbd=1&bd=1&cat_b2b_flag=0&searchfrom=lst&thumbnail=', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000327', 10.7785, 79.1124, 'Thanjavur', 'https://www.google.com/maps/search/?api=1&query=Bharath%20College%20of%20Science%20and%20Management%2C%20Trichy%20Main%20Road%2C%20AVP%20Azhagammal%20Nagar%2C%20Near%20New%20Bus%20Stand%2C%20Thanjavur%2C%20Tamil%20Nadu%20613005', TRUE);

-- Seeding Marudupandiyar College of Arts and Science
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000328', 'arts-thanjavur-marudupandiyar-college-of-arts', 'Marudupandiyar College of Arts and Science', 'Arts & Science', 'Thanjavur', 'Thanjavur', 'Trichy–Thanjavur High Road, Pillaiyarpatti, Thanjavur, Tamil Nadu 613403', NULL, NULL, 'Bharathidasan University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000328', 10.7687, 79.0623, 'Thanjavur', 'https://www.google.com/maps/search/?api=1&query=Marudupandiyar%20College%20of%20Arts%20and%20Science%2C%20Trichy%E2%80%93Thanjavur%20High%20Road%2C%20Pillaiyarpatti%2C%20Thanjavur%2C%20Tamil%20Nadu%20613403', TRUE);

-- Seeding Tamil University (Faculty of Arts & Humanities)
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000329', 'arts-thanjavur-tamil-university-faculty-of', 'Tamil University (Faculty of Arts & Humanities)', 'Arts & Science', 'Thanjavur', 'Thanjavur', 'Tamil University Road, Cholan Nagar, Thanjavur, Tamil Nadu 613010', NULL, NULL, 'University Grants Commission (UGC)', 'https://www.justdial.com/Thanjavur/Tamil-University-Vahai-Valaham-Cholan-Nagar/9999P4362-4362-091001164719-M9V5_BZDET?trkid=&term=&ncatid=10891805&area=&search=Top%20Arts%20Institutions%20:%20Arts%20Colleges%20in%20Thanjavur&mncatname=Arts%20Colleges&ftterm=&csell=_cross-sell&oncatid=10106380&abd_btn=Send%20Enquiry&abd_heading=Colleges&isOpenAbd=1&bd=1&cat_b2b_flag=0&searchfrom=lst&thumbnail=', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000329', 10.7285, 79.1012, 'Thanjavur', 'https://www.google.com/maps/search/?api=1&query=Tamil%20University%20%28Faculty%20of%20Arts%20%26%20Humanities%29%2C%20Tamil%20University%20Road%2C%20Cholan%20Nagar%2C%20Thanjavur%2C%20Tamil%20Nadu%20613010', TRUE);

-- Seeding Enathi Rajappa Arts and Science College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000330', 'arts-thanjavur-enathi-rajappa-arts-and', 'Enathi Rajappa Arts and Science College', 'Arts & Science', 'Thanjavur District', 'Thanjavur', 'Pattukkottai Road, Enathi, Thanjavur District, Tamil Nadu 614615', NULL, NULL, 'Bharathidasan University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000330', 10.4811, 79.2989, 'Thanjavur District', 'https://www.google.com/maps/search/?api=1&query=Enathi%20Rajappa%20Arts%20and%20Science%20College%2C%20Pattukkottai%20Road%2C%20Enathi%2C%20Thanjavur%20District%2C%20Tamil%20Nadu%20614615', TRUE);

-- Seeding Mass College of Arts and Science
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000331', 'arts-thanjavur-mass-college-of-arts', 'Mass College of Arts and Science', 'Arts & Science', 'Thanjavur District', 'Thanjavur', 'Chennai Salai, Kallapuliyur, Kumbakonam, Thanjavur District, Tamil Nadu 612103', NULL, NULL, 'Bharathidasan University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000331', 11.0181, 79.4119, 'Thanjavur District', 'https://www.google.com/maps/search/?api=1&query=Mass%20College%20of%20Arts%20and%20Science%2C%20Chennai%20Salai%2C%20Kallapuliyur%2C%20Kumbakonam%2C%20Thanjavur%20District%2C%20Tamil%20Nadu%20612103', TRUE);

-- Seeding H.H. The Rajah's College (Autonomous)
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000332', 'arts-pudukkottai-hh-the-rajahs-college', 'H.H. The Rajah''s College (Autonomous)', 'Arts & Science', 'Pudukkottai', 'Pudukkottai', 'Thirumayam Road, Santhanathapuram, Pudukkottai, Tamil Nadu 622001', NULL, NULL, 'Bharathidasan University', 'https://www.justdial.com/Pudukkottai/H-H-The-Rajahs-College-For-Men-Near-Court-Santhanathapuram/9999P4322-4322-101225150638-L4X5_BZDET?trkid=&term=&ncatid=10891805&area=&search=Top%20Arts%20Institutions%20:%20Arts%20Colleges%20in%20Pudukkottai&mncatname=Arts%20Colleges&ftterm=&csell=_cross-sell&oncatid=10106380&abd_btn=Send%20Enquiry&abd_heading=Colleges&isOpenAbd=1&bd=1&cat_b2b_flag=0&searchfrom=lst&thumbnail=', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000332', 10.3754, 78.8185, 'Pudukkottai', 'https://www.google.com/maps/search/?api=1&query=H.H.%20The%20Rajah%27s%20College%20%28Autonomous%29%2C%20Thirumayam%20Road%2C%20Santhanathapuram%2C%20Pudukkottai%2C%20Tamil%20Nadu%20622001', TRUE);

-- Seeding Government Arts College for Women
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000333', 'arts-pudukkottai-government-arts-college-for', 'Government Arts College for Women', 'Arts & Science', 'Pudukkottai', 'Pudukkottai', 'Sathiyamoorthy Road, Near Rani Higher Secondary School, Santhanapuram, Pudukkottai, Tamil Nadu 622001', NULL, NULL, 'Bharathidasan University', 'https://www.justdial.com/Pudukkottai/Govt-Arts-College-For-Women-Near-Rani-Higher-Secondary-School-Santhanapuram-Pudhukottai/9999P4322-4322-101225150844-Z8T8_BZDET?trkid=&term=&ncatid=10891805&area=&search=Top%20Arts%20Institutions%20:%20Arts%20Colleges%20in%20Pudukkottai&mncatname=Arts%20Colleges&ftterm=&csell=_cross-sell&oncatid=10106380&abd_btn=Send%20Enquiry&abd_heading=Colleges&isOpenAbd=1&bd=1&cat_b2b_flag=0&searchfrom=lst&thumbnail=', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000333', 10.3854, 78.8212, 'Pudukkottai', 'https://www.google.com/maps/search/?api=1&query=Government%20Arts%20College%20for%20Women%2C%20Sathiyamoorthy%20Road%2C%20Near%20Rani%20Higher%20Secondary%20School%2C%20Santhanapuram%2C%20Pudukkottai%2C%20Tamil%20Nadu%20622001', TRUE);

-- Seeding J.J. College of Arts & Science (Autonomous)
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000334', 'arts-pudukkottai-jj-college-of-arts', 'J.J. College of Arts & Science (Autonomous)', 'Arts & Science', 'Pudukkottai', 'Pudukkottai', 'J.J. Nagar, Sivapuram Post, Pudukkottai, Tamil Nadu 622422', NULL, NULL, 'Bharathidasan University', 'https://www.justdial.com/Pudukkottai/J-J-College-Of-Arts-Science-J-J-Nagar-Sivapuram/0431P431STD1200738_BZDET?trkid=&term=&ncatid=10891805&area=&search=Top%20Arts%20Institutions%20:%20Arts%20Colleges%20in%20Pudukkottai&mncatname=Arts%20Colleges&ftterm=&csell=_cross-sell&oncatid=10106380&abd_btn=Send%20Enquiry&abd_heading=Colleges&isOpenAbd=1&bd=1&cat_b2b_flag=0&searchfrom=lst&thumbnail=', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000334', 10.3524, 78.8456, 'Pudukkottai', 'https://www.google.com/maps/search/?api=1&query=J.J.%20College%20of%20Arts%20%26%20Science%20%28Autonomous%29%2C%20J.J.%20Nagar%2C%20Sivapuram%20Post%2C%20Pudukkottai%2C%20Tamil%20Nadu%20622422', TRUE);

-- Seeding M.I.E.T. Arts & Science College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000335', 'arts-pudukkottai-miet-arts-science-college', 'M.I.E.T. Arts & Science College', 'Arts & Science', 'Pudukkottai District', 'Pudukkottai', 'Trichy–Pudukkottai Main Road, Gundur, Mathur, Pudukkottai District, Tamil Nadu 622515', NULL, NULL, 'Bharathidasan University', 'https://www.justdial.com/Pudukkottai/M-I-E-T-Arts-Science-College-Mathur/9999P4322-4322-191121002336-V9M1_BZDET?trkid=&term=&ncatid=10891805&area=&search=Top%20Arts%20Institutions%20:%20Arts%20Colleges%20in%20Pudukkottai&mncatname=Arts%20Colleges&ftterm=&csell=_cross-sell&oncatid=10106380&abd_btn=Send%20Enquiry&abd_heading=Colleges&isOpenAbd=1&bd=1&cat_b2b_flag=0&searchfrom=lst&thumbnail=', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000335', 10.7023, 78.7845, 'Pudukkottai District', 'https://www.google.com/maps/search/?api=1&query=M.I.E.T.%20Arts%20%26%20Science%20College%2C%20Trichy%E2%80%93Pudukkottai%20Main%20Road%2C%20Gundur%2C%20Mathur%2C%20Pudukkottai%20District%2C%20Tamil%20Nadu%20622515', TRUE);

-- Seeding Sudharsan College of Arts & Science
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000336', 'arts-pudukkottai-sudharsan-college-of-arts', 'Sudharsan College of Arts & Science', 'Arts & Science', 'Pudukkottai', 'Pudukkottai', 'Perumanadu, Kodandaramapuram Post, Pudukkottai, Tamil Nadu 622104', NULL, NULL, 'Bharathidasan University', 'https://www.justdial.com/Pudukkottai/Sudharsan-College-Of-Arts-Science-Perumanadu-Kodandaramapuram/0431P431STD1700160_BZDET?trkid=&term=&ncatid=10891805&area=&search=Top%20Arts%20Institutions%20:%20Arts%20Colleges%20in%20Pudukkottai&mncatname=Arts%20Colleges&ftterm=&csell=_cross-sell&oncatid=10106380&abd_btn=Send%20Enquiry&abd_heading=Colleges&isOpenAbd=1&bd=1&cat_b2b_flag=0&searchfrom=lst&thumbnail=', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000336', 10.4124, 78.8654, 'Pudukkottai', 'https://www.google.com/maps/search/?api=1&query=Sudharsan%20College%20of%20Arts%20%26%20Science%2C%20Perumanadu%2C%20Kodandaramapuram%20Post%2C%20Pudukkottai%2C%20Tamil%20Nadu%20622104', TRUE);

-- Seeding Sri Bharathi Arts & Science College for Women
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000337', 'arts-pudukkottai-sri-bharathi-arts-science', 'Sri Bharathi Arts & Science College for Women', 'Arts & Science', 'Pudukkottai', 'Pudukkottai', 'Pudukkottai–Aranthangi Road, Kaikurichi, Pudukkottai, Tamil Nadu 622303', NULL, NULL, 'Bharathidasan University', 'https://www.justdial.com/Pudukkottai/Sri-Bharathi-Arts-College-Ladies-Kaikurichi/9999P4322-4322-120713111344-E2T3_BZDET?trkid=&term=&ncatid=10891805&area=&search=Top%20Arts%20Institutions%20:%20Arts%20Colleges%20in%20Pudukkottai&mncatname=Arts%20Colleges&ftterm=&csell=_cross-sell&oncatid=10106380&abd_btn=Send%20Enquiry&abd_heading=Colleges&isOpenAbd=1&bd=1&cat_b2b_flag=0&searchfrom=lst&thumbnail=', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000337', 10.3544, 78.847, 'Pudukkottai', 'https://www.google.com/maps/search/?api=1&query=Sri%20Bharathi%20Arts%20%26%20Science%20College%20for%20Women%2C%20Pudukkottai%E2%80%93Aranthangi%20Road%2C%20Kaikurichi%2C%20Pudukkottai%2C%20Tamil%20Nadu%20622303', TRUE);

-- Seeding Mother Terasa College of Arts & Science
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000338', 'arts-pudukkottai-mother-terasa-college-of', 'Mother Terasa College of Arts & Science', 'Arts & Science', 'Pudukkottai District', 'Pudukkottai', 'Mettu Road, Mettusalai, Illuppur Taluk, Pudukkottai District, Tamil Nadu 621316', NULL, NULL, 'Bharathidasan University', 'https://www.justdial.com/Pudukkottai/Mother-Terasa-College-Of-Arts-Mettusalai/9999P4322-4322-111207210602-T6J8_BZDET?trkid=&term=&ncatid=10891805&area=&search=Top%20Arts%20Institutions%20:%20Arts%20Colleges%20in%20Pudukkottai&mncatname=Arts%20Colleges&ftterm=&csell=_cross-sell&oncatid=10106380&abd_btn=Send%20Enquiry&abd_heading=Colleges&isOpenAbd=1&bd=1&cat_b2b_flag=0&searchfrom=lst&thumbnail=', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000338', 10.4845, 78.6854, 'Pudukkottai District', 'https://www.google.com/maps/search/?api=1&query=Mother%20Terasa%20College%20of%20Arts%20%26%20Science%2C%20Mettu%20Road%2C%20Mettusalai%2C%20Illuppur%20Taluk%2C%20Pudukkottai%20District%2C%20Tamil%20Nadu%20621316', TRUE);

-- Seeding Naina Mohamed College of Arts & Science
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000339', 'arts-pudukkottai-naina-mohamed-college-of', 'Naina Mohamed College of Arts & Science', 'Arts & Science', 'Pudukkottai District', 'Pudukkottai', 'Rajendrapuram, Aranthangi, Pudukkottai District, Tamil Nadu 614624', NULL, NULL, 'Bharathidasan University', 'https://www.justdial.com/Pudukkottai/Naina-Mohamed-College-Rajendrapuram-Arantangi/9999P4322-4322-170712103600-R7V8_BZDET?trkid=&term=&ncatid=10891805&area=&search=Top%20Arts%20Institutions%20:%20Arts%20Colleges%20in%20Pudukkottai&mncatname=Arts%20Colleges&ftterm=&csell=_cross-sell&oncatid=10106380&abd_btn=Send%20Enquiry&abd_heading=Colleges&isOpenAbd=1&bd=1&cat_b2b_flag=0&searchfrom=lst&thumbnail=', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000339', 10.2113, 79.0334, 'Pudukkottai District', 'https://www.google.com/maps/search/?api=1&query=Naina%20Mohamed%20College%20of%20Arts%20%26%20Science%2C%20Rajendrapuram%2C%20Aranthangi%2C%20Pudukkottai%20District%2C%20Tamil%20Nadu%20614624', TRUE);

-- Seeding Annai Khadeeja Arts & Science College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000340', 'arts-pudukkottai-annai-khadeeja-arts-science', 'Annai Khadeeja Arts & Science College', 'Arts & Science', 'Pudukkottai District', 'Pudukkottai', 'Mumpalai, Manamelkudi, Pudukkottai District, Tamil Nadu 614620', NULL, NULL, 'Bharathidasan University', 'https://www.justdial.com/Pudukkottai/Annai-Khadeeja-Arts-Science-College-Manamelkudii/9999P4322-4322-170608213743-B4G2_BZDET?trkid=&term=&ncatid=10891805&area=&search=Top%20Arts%20Institutions%20:%20Arts%20Colleges%20in%20Pudukkottai&mncatname=Arts%20Colleges&ftterm=&csell=_cross-sell&oncatid=10106380&abd_btn=Send%20Enquiry&abd_heading=Colleges&isOpenAbd=1&bd=1&cat_b2b_flag=0&searchfrom=lst&thumbnail=', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000340', 10.0706, 79.2287, 'Pudukkottai District', 'https://www.google.com/maps/search/?api=1&query=Annai%20Khadeeja%20Arts%20%26%20Science%20College%2C%20Mumpalai%2C%20Manamelkudi%2C%20Pudukkottai%20District%2C%20Tamil%20Nadu%20614620', TRUE);

-- Seeding A.D.M. College for Women (Autonomous)
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000341', 'arts-nagapattinam-adm-college-for-women', 'A.D.M. College for Women (Autonomous)', 'Arts & Science', 'Nagapattinam', 'Nagapattinam', 'College Road, Velippalayam, Nagapattinam, Tamil Nadu 611001', NULL, NULL, 'Bharathidasan University', 'https://www.justdial.com/Nagapattinam/A-D-M-College-For-Women-Velippalayam/9999P4365-4365-180821032706-L5J7_BZDET?trkid=&term=&ncatid=10891805&area=&search=Top%20Arts%20Institutions%20:%20Arts%20Colleges%20in%20Nagapattinam&mncatname=Arts%20Colleges&ftterm=&csell=_cross-sell&oncatid=10106380&abd_btn=Send%20Enquiry&abd_heading=Colleges&isOpenAbd=1&bd=1&cat_b2b_flag=0&searchfrom=lst&thumbnail=', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000341', 10.7784, 79.8456, 'Nagapattinam', 'https://www.google.com/maps/search/?api=1&query=A.D.M.%20College%20for%20Women%20%28Autonomous%29%2C%20College%20Road%2C%20Velippalayam%2C%20Nagapattinam%2C%20Tamil%20Nadu%20611001', TRUE);

-- Seeding E.G.S. Pillay Arts & Science College (Autonomous)
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000342', 'arts-nagapattinam-egs-pillay-arts-science', 'E.G.S. Pillay Arts & Science College (Autonomous)', 'Arts & Science', 'Nagapattinam', 'Nagapattinam', 'Old Nagore Road, Thethi Nagar, Nagore, Nagapattinam, Tamil Nadu 611002', NULL, NULL, 'Bharathidasan University', 'https://www.justdial.com/Nagore/EGSPillay-Arts-Science-College-Nagar-Street/9999P4365-4365-170925050157-Z9P4_BZDET?trkid=&term=&ncatid=10891805&area=&search=Top%20Arts%20Institutions%20:%20Arts%20Colleges%20in%20Nagapattinam&mncatname=Arts%20Colleges&ftterm=&csell=_cross-sell&oncatid=10106380&abd_btn=Send%20Enquiry&abd_heading=Colleges&isOpenAbd=1&bd=1&cat_b2b_flag=0&searchfrom=lst&thumbnail=', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000342', 10.7923, 79.8312, 'Nagapattinam', 'https://www.google.com/maps/search/?api=1&query=E.G.S.%20Pillay%20Arts%20%26%20Science%20College%20%28Autonomous%29%2C%20Old%20Nagore%20Road%2C%20Thethi%20Nagar%2C%20Nagore%2C%20Nagapattinam%2C%20Tamil%20Nadu%20611002', TRUE);

-- Seeding Government Arts and Science College, Nagapattinam
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000343', 'arts-nagapattinam-government-arts-and-science', 'Government Arts and Science College, Nagapattinam', 'Arts & Science', 'Nagapattinam', 'Nagapattinam', 'Government College Campus, Nagapattinam, Tamil Nadu 611001', NULL, NULL, 'Bharathidasan University', 'https://www.justdial.com/Nagapattinam/Arts-Colleges/nct-10891805', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000343', 10.7654, 79.8412, 'Nagapattinam', 'https://www.google.com/maps/search/?api=1&query=Government%20Arts%20and%20Science%20College%2C%20Nagapattinam%2C%20Government%20College%20Campus%2C%20Nagapattinam%2C%20Tamil%20Nadu%20611001', TRUE);

-- Seeding Sir Issac Newton Arts & Science College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000344', 'arts-nagapattinam-sir-issac-newton-arts', 'Sir Issac Newton Arts & Science College', 'Arts & Science', 'Nagapattinam', 'Nagapattinam', 'Papakovil, Velippalayam, Nagapattinam, Tamil Nadu 611002', NULL, NULL, 'Bharathidasan University', 'https://www.justdial.com/Nagapattinam/Sir-Issac-Newton-Arts-College-Velippalayam/9999P4365-4365-120713102228-K8P8_BZDET?trkid=&term=&ncatid=10891805&area=&search=Top%20Arts%20Institutions%20:%20Arts%20Colleges%20in%20Nagapattinam&mncatname=Arts%20Colleges&ftterm=&csell=_cross-sell&oncatid=10106380&abd_btn=Send%20Enquiry&abd_heading=Colleges&isOpenAbd=1&bd=1&cat_b2b_flag=0&searchfrom=lst&thumbnail=', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000344', 10.7512, 79.8214, 'Nagapattinam', 'https://www.google.com/maps/search/?api=1&query=Sir%20Issac%20Newton%20Arts%20%26%20Science%20College%2C%20Papakovil%2C%20Velippalayam%2C%20Nagapattinam%2C%20Tamil%20Nadu%20611002', TRUE);

-- Seeding Dr. M. Sivakkannu Women's Arts & Science College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000345', 'arts-nagapattinam-dr-m-sivakkannu-womens', 'Dr. M. Sivakkannu Women''s Arts & Science College', 'Arts & Science', 'Nagapattinam District', 'Nagapattinam', 'Ayakkarambalam I Sethi, Vedaranyam Taluk, Nagapattinam District, Tamil Nadu 614707', NULL, NULL, 'Bharathidasan University', 'https://www.justdial.com/Nagapattinam/Dr-M-Sivakkannu-Womens-Arts-Science-College-Ayakkarambalam-I-Sethi/9999P4365-4365-171127193704-L9K3_BZDET?trkid=&term=&ncatid=10891805&area=&search=Top%20Arts%20Institutions%20:%20Arts%20Colleges%20in%20Nagapattinam&mncatname=Arts%20Colleges&ftterm=&csell=_cross-sell&oncatid=10106380&abd_btn=Send%20Enquiry&abd_heading=Colleges&isOpenAbd=1&bd=1&cat_b2b_flag=0&searchfrom=lst&thumbnail=', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000345', 10.3412, 79.8123, 'Nagapattinam District', 'https://www.google.com/maps/search/?api=1&query=Dr.%20M.%20Sivakkannu%20Women%27s%20Arts%20%26%20Science%20College%2C%20Ayakkarambalam%20I%20Sethi%2C%20Vedaranyam%20Taluk%2C%20Nagapattinam%20District%2C%20Tamil%20Nadu%20614707', TRUE);

-- Seeding Government Arts and Science College, Vedaranyam
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000346', 'arts-nagapattinam-government-arts-and-science-vedaranyam', 'Government Arts and Science College, Vedaranyam', 'Arts & Science', 'Nagapattinam District', 'Nagapattinam', 'Nagai Main Road, Vedaranyam, Nagapattinam District, Tamil Nadu 614810', NULL, NULL, 'Bharathidasan University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000346', 10.3845, 79.8412, 'Nagapattinam District', 'https://www.google.com/maps/search/?api=1&query=Government%20Arts%20and%20Science%20College%2C%20Vedaranyam%2C%20Nagai%20Main%20Road%2C%20Vedaranyam%2C%20Nagapattinam%20District%2C%20Tamil%20Nadu%20614810', TRUE);

-- Seeding Kalaimahal Arts & Science College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000347', 'arts-nagapattinam-kalaimahal-arts-science-college', 'Kalaimahal Arts & Science College', 'Arts & Science', 'Nagapattinam', 'Nagapattinam', 'Kovil Street, Velippalayam, Nagapattinam, Tamil Nadu 611001', NULL, NULL, 'Bharathidasan University', 'https://www.justdial.com/Nagapattinam/Kalaimahal-Atrs-Science-College-Velippalayam/9999P4365-4365-120724124616-V7M9_BZDET?trkid=&term=&ncatid=10891805&area=&search=Top%20Arts%20Institutions%20:%20Arts%20Colleges%20in%20Nagapattinam&mncatname=Arts%20Colleges&ftterm=&csell=_cross-sell&oncatid=10106380&abd_btn=Send%20Enquiry&abd_heading=Colleges&isOpenAbd=1&bd=1&cat_b2b_flag=0&searchfrom=lst&thumbnail=', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000347', 10.77, 79.8434, 'Nagapattinam', 'https://www.google.com/maps/search/?api=1&query=Kalaimahal%20Arts%20%26%20Science%20College%2C%20Kovil%20Street%2C%20Velippalayam%2C%20Nagapattinam%2C%20Tamil%20Nadu%20611001', TRUE);

-- Seeding A.V.C. College (Autonomous)
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000348', 'arts-mayiladuthurai-avc-college-autonomous', 'A.V.C. College (Autonomous)', 'Arts & Science', 'Mayiladuthurai', 'Mayiladuthurai', 'Mayiladuthurai - Akkur Road, Mannampandal, Mayiladuthurai, Tamil Nadu 609305', NULL, NULL, 'Bharathidasan University', 'https://www.avccollege.net/contactus.html', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000348', 11.1042, 79.6925, 'Mayiladuthurai', 'https://www.google.com/maps/search/?api=1&query=A.V.C.%20College%20%28Autonomous%29%2C%20Mayiladuthurai%20-%20Akkur%20Road%2C%20Mannampandal%2C%20Mayiladuthurai%2C%20Tamil%20Nadu%20609305', TRUE);

-- Seeding Dharmapuram Gnanambigai Government Arts College for Women
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000349', 'arts-mayiladuthurai-dharmapuram-gnanambigai-government-arts', 'Dharmapuram Gnanambigai Government Arts College for Women', 'Arts & Science', 'Mayiladuthurai', 'Mayiladuthurai', 'Dharmapuram Road, Mayiladuthurai, Tamil Nadu 609001', NULL, NULL, 'Bharathidasan University', 'https://dggacollege.edu.in/contact.php', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000349', 11.1012, 79.6612, 'Mayiladuthurai', 'https://www.google.com/maps/search/?api=1&query=Dharmapuram%20Gnanambigai%20Government%20Arts%20College%20for%20Women%2C%20Dharmapuram%20Road%2C%20Mayiladuthurai%2C%20Tamil%20Nadu%20609001', TRUE);

-- Seeding Dharmapuram Adhinam Arts College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000350', 'arts-mayiladuthurai-dharmapuram-adhinam-arts-college', 'Dharmapuram Adhinam Arts College', 'Arts & Science', 'Mayiladuthurai', 'Mayiladuthurai', 'Tharangai Main Road, Dharmapuram, Mayiladuthurai, Tamil Nadu 609001', NULL, NULL, 'Bharathidasan University', 'https://www.justdial.com/Mayiladuthurai/Dharmapuram-Adhinam-Arts-College-Dharmapuram/9999P47485-47485-101207182331-M9W3_BZDET?trkid=&term=&ncatid=10891805&area=&search=Top%20Arts%20Institutions%20:%20Arts%20Colleges%20in%20Mayiladuthurai&mncatname=Arts%20Colleges&ftterm=&csell=_cross-sell&oncatid=10106380&abd_btn=Send%20Enquiry&abd_heading=Colleges&isOpenAbd=1&bd=1&cat_b2b_flag=0&searchfrom=lst&thumbnail=', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000350', 11.1045, 79.6645, 'Mayiladuthurai', 'https://www.google.com/maps/search/?api=1&query=Dharmapuram%20Adhinam%20Arts%20College%2C%20Tharangai%20Main%20Road%2C%20Dharmapuram%2C%20Mayiladuthurai%2C%20Tamil%20Nadu%20609001', TRUE);

-- Seeding TBML College (Tranquebar Bishop Manikam Lutheran College)
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000351', 'arts-mayiladuthurai-tbml-college-tranquebar-bishop', 'TBML College (Tranquebar Bishop Manikam Lutheran College)', 'Arts & Science', 'Mayiladuthurai District', 'Mayiladuthurai', 'College Road, Porayar, Mayiladuthurai District, Tamil Nadu 609307', NULL, NULL, 'Bharathidasan University', 'https://www.justdial.com/Mayiladuthurai/TBML-College-Porayar/9999P4362-4362-101228180739-V1C7_BZDET?trkid=&term=&ncatid=10891805&area=&search=Top%20Arts%20Institutions%20:%20Arts%20Colleges%20in%20Mayiladuthurai&mncatname=Arts%20Colleges&ftterm=&csell=_cross-sell&oncatid=10106380&abd_btn=Send%20Enquiry&abd_heading=Colleges&isOpenAbd=1&bd=1&cat_b2b_flag=0&searchfrom=lst&thumbnail=', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000351', 11.0212, 79.8123, 'Mayiladuthurai District', 'https://www.google.com/maps/search/?api=1&query=TBML%20College%20%28Tranquebar%20Bishop%20Manikam%20Lutheran%20College%29%2C%20College%20Road%2C%20Porayar%2C%20Mayiladuthurai%20District%2C%20Tamil%20Nadu%20609307', TRUE);

-- Seeding Poompuhar College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000352', 'arts-mayiladuthurai-poompuhar-college', 'Poompuhar College', 'Arts & Science', 'Mayiladuthurai District', 'Mayiladuthurai', 'Melaiyur, Sirkali Taluk, Mayiladuthurai District, Tamil Nadu 609304', NULL, NULL, 'Bharathidasan University', 'https://www.justdial.com/Mayiladuthurai/Poompuhar-College-Near-Melaiyur-Koranad/9999P47485-47485-101225101712-M4G7_BZDET?trkid=&term=&ncatid=10891805&area=&search=Top%20Arts%20Institutions%20:%20Arts%20Colleges%20in%20Mayiladuthurai&mncatname=Arts%20Colleges&ftterm=&csell=_cross-sell&oncatid=10106380&abd_btn=Send%20Enquiry&abd_heading=Colleges&isOpenAbd=1&bd=1&cat_b2b_flag=0&searchfrom=lst&thumbnail=', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000352', 11.1214, 79.8512, 'Mayiladuthurai District', 'https://www.google.com/maps/search/?api=1&query=Poompuhar%20College%2C%20Melaiyur%2C%20Sirkali%20Taluk%2C%20Mayiladuthurai%20District%2C%20Tamil%20Nadu%20609304', TRUE);

-- Seeding ARC Viswanathan College of Arts & Science
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000353', 'arts-mayiladuthurai-arc-viswanathan-college-of', 'ARC Viswanathan College of Arts & Science', 'Arts & Science', 'Mayiladuthurai', 'Mayiladuthurai', 'Sitharkkadu, Mayiladuthurai West, Mayiladuthurai, Tamil Nadu 609001', NULL, NULL, 'Bharathidasan University', 'https://www.justdial.com/Mayiladuthurai/ARC-Viswanathan-College-Of-Arts-Science-Mayiladuthurai-West/9999P4364-4364-170605105411-X9T5_BZDET?trkid=&term=&ncatid=10891805&area=&search=Top%20Arts%20Institutions%20:%20Arts%20Colleges%20in%20Mayiladuthurai&mncatname=Arts%20Colleges&ftterm=&csell=_cross-sell&oncatid=10106380&abd_btn=Send%20Enquiry&abd_heading=Colleges&isOpenAbd=1&bd=1&cat_b2b_flag=0&searchfrom=lst&thumbnail=', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000353', 11.1124, 79.6385, 'Mayiladuthurai', 'https://www.google.com/maps/search/?api=1&query=ARC%20Viswanathan%20College%20of%20Arts%20%26%20Science%2C%20Sitharkkadu%2C%20Mayiladuthurai%20West%2C%20Mayiladuthurai%2C%20Tamil%20Nadu%20609001', TRUE);

-- Seeding Government Arts and Science College, Sirkali
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000354', 'arts-mayiladuthurai-government-arts-and-science', 'Government Arts and Science College, Sirkali', 'Arts & Science', 'Mayiladuthurai District', 'Mayiladuthurai', 'Erukkur, Sirkali Taluk, Mayiladuthurai District, Tamil Nadu 609108', NULL, NULL, 'Bharathidasan University', 'https://dggacollege.edu.in/', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000354', 11.2456, 79.7214, 'Mayiladuthurai District', 'https://www.google.com/maps/search/?api=1&query=Government%20Arts%20and%20Science%20College%2C%20Sirkali%2C%20Erukkur%2C%20Sirkali%20Taluk%2C%20Mayiladuthurai%20District%2C%20Tamil%20Nadu%20609108', TRUE);

-- Seeding Dheen College of Arts & Science
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000355', 'arts-mayiladuthurai-dheen-college-of-arts', 'Dheen College of Arts & Science', 'Arts & Science', 'Mayiladuthurai', 'Mayiladuthurai', 'Needur, Kanganamputhur, Mayiladuthurai, Tamil Nadu 609203', NULL, NULL, 'Bharathidasan University', 'https://www.justdial.com/Mayiladuthurai/Dheen-Arts-And-Science-College-Kanganamputhur/9999P4364-4364-110127191213-C6T9_BZDET?trkid=&term=&ncatid=10891805&area=&search=Top%20Arts%20Institutions%20:%20Arts%20Colleges%20in%20Mayiladuthurai&mncatname=Arts%20Colleges&ftterm=&csell=_cross-sell&oncatid=10106380&abd_btn=Send%20Enquiry&abd_heading=Colleges&isOpenAbd=1&bd=1&cat_b2b_flag=0&searchfrom=lst&thumbnail=', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000355', 11.1099, 79.6546, 'Mayiladuthurai', 'https://www.google.com/maps/search/?api=1&query=Dheen%20College%20of%20Arts%20%26%20Science%2C%20Needur%2C%20Kanganamputhur%2C%20Mayiladuthurai%2C%20Tamil%20Nadu%20609203', TRUE);

-- Seeding Government Arts College, Karur (Autonomous)
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000356', 'arts-karur-government-arts-college-karur', 'Government Arts College, Karur (Autonomous)', 'Arts & Science', 'Karur', 'Karur', 'Karur Main Road, Thanthonimalai, Karur, Tamil Nadu 639005', NULL, NULL, 'Bharathidasan University', 'https://www.justdial.com/Karur/Karur-Government-Arts-College-Iyer-Malai-Thanthonimalai/9999P4323-4323-110111102433-K4S4_BZDET?trkid=&term=&ncatid=10891805&area=&search=Top%20Arts%20Institutions%20:%20Arts%20Colleges%20in%20Karur&mncatname=Arts%20Colleges&ftterm=&csell=_cross-sell&oncatid=10106380&abd_btn=Send%20Enquiry&abd_heading=Colleges&isOpenAbd=1&bd=1&cat_b2b_flag=0&searchfrom=lst&thumbnail=', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000356', 10.9412, 78.0754, 'Karur', 'https://www.google.com/maps/search/?api=1&query=Government%20Arts%20College%2C%20Karur%20%28Autonomous%29%2C%20Karur%20Main%20Road%2C%20Thanthonimalai%2C%20Karur%2C%20Tamil%20Nadu%20639005', TRUE);

-- Seeding Valluvar College of Science & Management
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000357', 'arts-karur-valluvar-college-of-science', 'Valluvar College of Science & Management', 'Arts & Science', 'Karur', 'Karur', 'Madurai Bypass Road, Puthambur, Karur, Tamil Nadu 639003', NULL, NULL, 'Bharathidasan University', 'https://www.justdial.com/Karur/Valluvar-College-Of-Science-Management-Puthambur/9999P4323-4323-101123165637-Z6M2_BZDET?trkid=&term=&ncatid=10891805&area=&search=Top%20Arts%20Institutions%20:%20Arts%20Colleges%20in%20Karur&mncatname=Arts%20Colleges&ftterm=&csell=_cross-sell&oncatid=10106380&abd_btn=Send%20Enquiry&abd_heading=Colleges&isOpenAbd=1&bd=1&cat_b2b_flag=0&searchfrom=lst&thumbnail=', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000357', 10.8845, 78.0812, 'Karur', 'https://www.google.com/maps/search/?api=1&query=Valluvar%20College%20of%20Science%20%26%20Management%2C%20Madurai%20Bypass%20Road%2C%20Puthambur%2C%20Karur%2C%20Tamil%20Nadu%20639003', TRUE);

-- Seeding Kongu College of Arts and Science
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000358', 'arts-karur-kongu-college-of-arts', 'Kongu College of Arts and Science', 'Arts & Science', 'Karur', 'Karur', 'Dheeran Chinna Malai Nagar, Near Barani Park School, Vennamalai, Karur, Tamil Nadu 639006', NULL, NULL, 'Bharathidasan University', 'https://www.justdial.com/Karur/Kongu-College-Of-Arts-And-Science-Near-Barani-Park-Matriculation-School-Dheeran-Chinna-Malai-Nagar-Kadaparai-Vennamalai/9999P4323-4323-110105134606-C9L8_BZDET?trkid=&term=&ncatid=10891805&area=&search=Top%20Arts%20Institutions%20:%20Arts%20Colleges%20in%20Karur&mncatname=Arts%20Colleges&ftterm=&csell=_cross-sell&oncatid=10106380&abd_btn=Send%20Enquiry&abd_heading=Colleges&isOpenAbd=1&bd=1&cat_b2b_flag=0&searchfrom=lst&thumbnail=', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000358', 11.0024, 78.0912, 'Karur', 'https://www.google.com/maps/search/?api=1&query=Kongu%20College%20of%20Arts%20and%20Science%2C%20Dheeran%20Chinna%20Malai%20Nagar%2C%20Near%20Barani%20Park%20School%2C%20Vennamalai%2C%20Karur%2C%20Tamil%20Nadu%20639006', TRUE);

-- Seeding Annai Women's College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000359', 'arts-karur-annai-womens-college', 'Annai Women''s College', 'Arts & Science', 'Karur', 'Karur', 'Near TNPL Factory, Punnamchatram, Karur, Tamil Nadu 639136', NULL, NULL, 'Bharathidasan University', 'https://www.justdial.com/Karur/Annai-Womens-College-Near-Tnpl-Factory-Punnamchatram/9999P4324-4324-091006151409-Z2Z2_BZDET?trkid=&term=&ncatid=10891805&area=&search=Top%20Arts%20Institutions%20:%20Arts%20Colleges%20in%20Karur&mncatname=Arts%20Colleges&ftterm=&csell=_cross-sell&oncatid=10106380&abd_btn=Send%20Enquiry&abd_heading=Colleges&isOpenAbd=1&bd=1&cat_b2b_flag=0&searchfrom=lst&thumbnail=', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000359', 11.0123, 77.9412, 'Karur', 'https://www.google.com/maps/search/?api=1&query=Annai%20Women%27s%20College%2C%20Near%20TNPL%20Factory%2C%20Punnamchatram%2C%20Karur%2C%20Tamil%20Nadu%20639136', TRUE);

-- Seeding Sri Amaraavathi College of Arts and Science
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000360', 'arts-karur-sri-amaraavathi-college-of', 'Sri Amaraavathi College of Arts and Science', 'Arts & Science', 'Karur', 'Karur', 'Near Thirumalainathanpatti, Velliyanai, Karur, Tamil Nadu 639118', NULL, NULL, 'Bharathidasan University', 'https://www.justdial.com/Karur/Sri-Amaraavathi-College-Of-Arts-And-Science-Near-Thirumalainathanpatti-Velliyanai/9999P4324-4324-190426184554-G6G9_BZDET?trkid=&term=&ncatid=10891805&area=&search=Top%20Arts%20Institutions%20:%20Arts%20Colleges%20in%20Karur&mncatname=Arts%20Colleges&ftterm=&csell=_cross-sell&oncatid=10106380&abd_btn=Send%20Enquiry&abd_heading=Colleges&isOpenAbd=1&bd=1&cat_b2b_flag=0&searchfrom=lst&thumbnail=', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000360', 10.8712, 78.1012, 'Karur', 'https://www.google.com/maps/search/?api=1&query=Sri%20Amaraavathi%20College%20of%20Arts%20and%20Science%2C%20Near%20Thirumalainathanpatti%2C%20Velliyanai%2C%20Karur%2C%20Tamil%20Nadu%20639118', TRUE);

-- Seeding Jairams Arts & Science College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000361', 'arts-karur-jairams-arts-science-college', 'Jairams Arts & Science College', 'Arts & Science', 'Karur', 'Karur', 'Attamparumpu, Near Velammal School, Kakkavadi, Karur, Tamil Nadu 639003', NULL, NULL, 'Bharathidasan University', 'https://www.justdial.com/Karur/Jairams-Arts-Science-College-Near-By-Velammal-School-Kakkavadi/9999P4324-4324-140228170920-H2A7_BZDET?trkid=&term=&ncatid=10891805&area=&search=Top%20Arts%20Institutions%20:%20Arts%20Colleges%20in%20Karur&mncatname=Arts%20Colleges&ftterm=&csell=_cross-sell&oncatid=10106380&abd_btn=Send%20Enquiry&abd_heading=Colleges&isOpenAbd=1&bd=1&cat_b2b_flag=0&searchfrom=lst&thumbnail=', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000361', 10.9023, 78.0912, 'Karur', 'https://www.google.com/maps/search/?api=1&query=Jairams%20Arts%20%26%20Science%20College%2C%20Attamparumpu%2C%20Near%20Velammal%20School%2C%20Kakkavadi%2C%20Karur%2C%20Tamil%20Nadu%20639003', TRUE);

-- Seeding Krishna College of Arts and Science
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000362', 'arts-karur-krishna-college-of-arts', 'Krishna College of Arts and Science', 'Arts & Science', 'Karur District', 'Karur', 'Palayam Road, Kolluthannipatti, Chinthamanipatti, Karur District, Tamil Nadu 639105', NULL, NULL, 'Bharathidasan University', 'https://www.justdial.com/Karur/Krishna-College-Of-Arts-And-Science-Kolluthannipatti-Chinthamanipatti/9999P4324-4324-240502123350-H8M7_BZDET?trkid=&term=&ncatid=10891805&area=&search=Top%20Arts%20Institutions%20:%20Arts%20Colleges%20in%20Karur&mncatname=Arts%20Colleges&ftterm=&csell=_cross-sell&oncatid=10106380&abd_btn=Send%20Enquiry&abd_heading=Colleges&isOpenAbd=1&bd=1&cat_b2b_flag=0&searchfrom=lst&thumbnail=', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000362', 10.8312, 78.1214, 'Karur District', 'https://www.google.com/maps/search/?api=1&query=Krishna%20College%20of%20Arts%20and%20Science%2C%20Palayam%20Road%2C%20Kolluthannipatti%2C%20Chinthamanipatti%2C%20Karur%20District%2C%20Tamil%20Nadu%20639105', TRUE);

-- Seeding Cambridge College of Arts and Science
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000363', 'arts-karur-cambridge-college-of-arts', 'Cambridge College of Arts and Science', 'Arts & Science', 'Karur District', 'Karur', 'Vettamangalam East, Vettamangalam, Karur District, Tamil Nadu 639117', NULL, NULL, 'Bharathidasan University', 'https://www.justdial.com/Karur/Cambridge-College-Of-Arts-And-Science-Vettamangalam/9999P4324-4324-170925024456-S4J2_BZDET?trkid=&term=&ncatid=10891805&area=&search=Top%20Arts%20Institutions%20:%20Arts%20Colleges%20in%20Karur&mncatname=Arts%20Colleges&ftterm=&csell=_cross-sell&oncatid=10106380&abd_btn=Send%20Enquiry&abd_heading=Colleges&isOpenAbd=1&bd=1&cat_b2b_flag=0&searchfrom=lst&thumbnail=', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000363', 11.0124, 77.9624, 'Karur District', 'https://www.google.com/maps/search/?api=1&query=Cambridge%20College%20of%20Arts%20and%20Science%2C%20Vettamangalam%20East%2C%20Vettamangalam%2C%20Karur%20District%2C%20Tamil%20Nadu%20639117', TRUE);

-- Seeding Cheran College of Physical Education, Sports and Science
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000364', 'arts-karur-cheran-college-of-physical', 'Cheran College of Physical Education, Sports and Science', 'Arts & Science', 'Karur', 'Karur', 'Karur Bypass Road, Punnamchatram, Karur, Tamil Nadu 639136', NULL, NULL, 'Tamil Nadu Physical Education and Sports University / Bharathidasan University', 'https://www.justdial.com/Karur/Cheran-College-Of-Physical-Education-Sports-and-Science-Punnamchatram/9999P4324-4324-221225033451-Z2A6_BZDET?trkid=&term=&ncatid=10891805&area=&search=Top%20Arts%20Institutions%20:%20Arts%20Colleges%20in%20Karur&mncatname=Arts%20Colleges&ftterm=&csell=_cross-sell&oncatid=10106380&abd_btn=Send%20Enquiry&abd_heading=Colleges&isOpenAbd=1&bd=1&cat_b2b_flag=0&searchfrom=lst&thumbnail=', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000364', 11.0054, 77.9356, 'Karur', 'https://www.google.com/maps/search/?api=1&query=Cheran%20College%20of%20Physical%20Education%2C%20Sports%20and%20Science%2C%20Karur%20Bypass%20Road%2C%20Punnamchatram%2C%20Karur%2C%20Tamil%20Nadu%20639136', TRUE);

-- Seeding Government Arts College, Ariyalur
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000365', 'arts-ariyalur-government-arts-college-ariyalur', 'Government Arts College, Ariyalur', 'Arts & Science', 'Ariyalur', 'Ariyalur', 'Rajaji Nagar, College Road, Ariyalur, Tamil Nadu 621713', NULL, NULL, 'Bharathidasan University', 'https://www.gacariyalur.ac.in/', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000365', 11.1464, 79.0753, 'Ariyalur', 'https://www.google.com/maps/search/?api=1&query=Government%20Arts%20College%2C%20Ariyalur%2C%20Rajaji%20Nagar%2C%20College%20Road%2C%20Ariyalur%2C%20Tamil%20Nadu%20621713', TRUE);

-- Seeding Government Arts and Science College, Jayankondam
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000366', 'arts-ariyalur-government-arts-and-science', 'Government Arts and Science College, Jayankondam', 'Arts & Science', 'Ariyalur', 'Ariyalur', 'Trichy-Chidambaram NH, Pudhuchavadi, Jayankondam, Ariyalur, Tamil Nadu 621802', NULL, NULL, 'Bharathidasan University', 'http://www.gascjayankondam.ac.in/', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000366', 11.2056, 79.4456, 'Ariyalur', 'https://www.google.com/maps/search/?api=1&query=Government%20Arts%20and%20Science%20College%2C%20Jayankondam%2C%20Trichy-Chidambaram%20NH%2C%20Pudhuchavadi%2C%20Jayankondam%2C%20Ariyalur%2C%20Tamil%20Nadu%20621802', TRUE);

-- Seeding Meenakshi Ramasamy Arts & Science College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000367', 'arts-ariyalur-meenakshi-ramasamy-arts-science', 'Meenakshi Ramasamy Arts & Science College', 'Arts & Science', 'Ariyalur', 'Ariyalur', 'Trichy Main Road, M.R Kalvi Nagar, Thathanur (PO), Udayarpalayam (TK), Ariyalur, Tamil Nadu 621804', NULL, NULL, 'Bharathidasan University', 'https://mrartscollege.org/', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000367', 11.2185, 79.4623, 'Ariyalur', 'https://www.google.com/maps/search/?api=1&query=Meenakshi%20Ramasamy%20Arts%20%26%20Science%20College%2C%20Trichy%20Main%20Road%2C%20M.R%20Kalvi%20Nagar%2C%20Thathanur%20%28PO%29%2C%20Udayarpalayam%20%28TK%29%2C%20Ariyalur%2C%20Tamil%20Nadu%20621804', TRUE);

-- Seeding Mother Gnanamma Women's College of Arts and Science
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000368', 'arts-ariyalur-mother-gnanamma-womens-college', 'Mother Gnanamma Women''s College of Arts and Science', 'Arts & Science', 'Ariyalur', 'Ariyalur', 'Varadarajanpet (Varadarajampettai), Andimadam Via, Jayankondam, Ariyalur, Tamil Nadu 621805', NULL, NULL, 'Bharathidasan University', 'https://www.tamilnaducolleges.org/arts-and-science-colleges-in-ariyalur-district/mother-gnanamma-womens-college-of-arts-and-science/1117', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000368', 11.2012, 79.4912, 'Ariyalur', 'https://www.google.com/maps/search/?api=1&query=Mother%20Gnanamma%20Women%27s%20College%20of%20Arts%20and%20Science%2C%20Varadarajanpet%20%28Varadarajampettai%29%2C%20Andimadam%20Via%2C%20Jayankondam%2C%20Ariyalur%2C%20Tamil%20Nadu%20621805', TRUE);

-- Seeding Modern Arts and Science College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000369', 'arts-ariyalur-modern-arts-and-science', 'Modern Arts and Science College', 'Arts & Science', 'Ariyalur', 'Ariyalur', 'Virudhachalam Road, Mahimaipuram, Jayankondam, Ariyalur, Tamil Nadu 621802', NULL, NULL, 'Bharathidasan University', 'https://www.dialmia.com/ariyalur/modern-arts-and-science-college?l_id=13603', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000369', 11.2054, 79.4312, 'Ariyalur', 'https://www.google.com/maps/search/?api=1&query=Modern%20Arts%20and%20Science%20College%2C%20Virudhachalam%20Road%2C%20Mahimaipuram%2C%20Jayankondam%2C%20Ariyalur%2C%20Tamil%20Nadu%20621802', TRUE);

-- Seeding National Arts and Science College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000370', 'arts-ariyalur-national-arts-and-science', 'National Arts and Science College', 'Arts & Science', 'Ariyalur', 'Ariyalur', 'Trichy Road, NH 227, Jayankondam, Ariyalur, Tamil Nadu 621802', NULL, NULL, 'Bharathidasan University', 'https://www.tamilnaducolleges.org/arts-and-science-colleges-in-ariyalur-district/national-arts-and-science-college/1115', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000370', 11.2112, 79.4412, 'Ariyalur', 'https://www.google.com/maps/search/?api=1&query=National%20Arts%20and%20Science%20College%2C%20Trichy%20Road%2C%20NH%20227%2C%20Jayankondam%2C%20Ariyalur%2C%20Tamil%20Nadu%20621802', TRUE);



-- Seeding Arts & Science Colleges Batch 2 (61 colleges)
-- =====================================================
-- Seeding Chikkanna Government Arts College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000371', 'arts-tiruppur-chikkanna-government-arts-college', 'Chikkanna Government Arts College', 'Arts & Science', 'Tiruppur', 'Tiruppur', 'College Road, Tiruppur North, Tiruppur, Tamil Nadu 641602', 1966, 'NAAC B++', 'Bharathiar University', 'https://cgac.in/', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000371', 11.1214, 77.3512, 'Tiruppur', 'https://www.google.com/maps/search/?api=1&query=Chikkanna%20Government%20Arts%20College%2C%20College%20Road%2C%20Tiruppur%20North%2C%20Tiruppur%2C%20Tamil%20Nadu%20641602', TRUE);

-- Seeding L.R.G. Government Arts College for Women
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000372', 'arts-tiruppur-lrg-government-arts-college', 'L.R.G. Government Arts College for Women', 'Arts & Science', 'Tiruppur', 'Tiruppur', 'Palladam Main Road, Near Collector Office, Tiruppur, Tamil Nadu 641604', 1971, 'NAAC A', 'Bharathiar University', 'https://lrggac.in/', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000372', 11.116278, 77.353222, 'Tiruppur', 'https://www.google.com/maps/search/?api=1&query=L.R.G.%20Government%20Arts%20College%20for%20Women%2C%20Palladam%20Main%20Road%2C%20Near%20Collector%20Office%2C%20Tiruppur%2C%20Tamil%20Nadu%20641604', TRUE);

-- Seeding Park's College (Autonomous)
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000373', 'arts-tiruppur-parks-college-autonomous', 'Park''s College (Autonomous)', 'Arts & Science', 'Tiruppur', 'Tiruppur', 'Chinnakarai, Palladam Main Road, Tiruppur, Tamil Nadu 641605', 1993, 'NAAC Accredited', 'Bharathiar University', 'https://parkscollege.ac.in/', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000373', 11.0001255, 76.9712185, 'Tiruppur', 'https://www.google.com/maps/search/?api=1&query=Park%27s%20College%20%28Autonomous%29%2C%20Chinnakarai%2C%20Palladam%20Main%20Road%2C%20Tiruppur%2C%20Tamil%20Nadu%20641605', TRUE);

-- Seeding NIFT-TEA College of Knitwear Fashion
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000374', 'arts-tiruppur-nifttea-college-of-knitwear', 'NIFT-TEA College of Knitwear Fashion', 'Arts & Science', 'Tiruppur', 'Tiruppur', '1/919, East of TEKIC, Mudalipalayam Post, Tiruppur, Tamil Nadu 641606', NULL, 'NAAC A+', 'Bharathiar University', 'https://nifttea.ac.in/', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000374', 11.107788, 77.354696, 'Tiruppur', 'https://www.google.com/maps/search/?api=1&query=NIFT-TEA%20College%20of%20Knitwear%20Fashion%2C%201/919%2C%20East%20of%20TEKIC%2C%20Mudalipalayam%20Post%2C%20Tiruppur%2C%20Tamil%20Nadu%20641606', TRUE);

-- Seeding Tiruppur Kumaran College for Women
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000375', 'arts-tiruppur-tiruppur-kumaran-college-for', 'Tiruppur Kumaran College for Women', 'Arts & Science', 'Tiruppur', 'Tiruppur', 'Box No. 18, Mangalam Road, S.R. Nagar, Tiruppur, Tamil Nadu 641687', NULL, 'N/A', 'Bharathiar University', 'http://www.tkcw.in/', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000375', 11.0977145, 77.3226114, 'Tiruppur', 'https://www.google.com/maps/search/?api=1&query=Tiruppur%20Kumaran%20College%20for%20Women%2C%20Box%20No.%2018%2C%20Mangalam%20Road%2C%20S.R.%20Nagar%2C%20Tiruppur%2C%20Tamil%20Nadu%20641687', TRUE);

-- Seeding Government Arts College, Udumalpet
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000376', 'arts-tiruppur-government-arts-college-udumalpet', 'Government Arts College, Udumalpet', 'Arts & Science', 'Tiruppur District', 'Tiruppur', 'Elaymuthur Pirivu, Udumalpet, Tiruppur District, Tamil Nadu 642126', 1971, 'NAAC Accredited', 'Bharathiar University', 'https://www.gacudpt.in/', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000376', 11.090155, 77.329314, 'Tiruppur District', 'https://www.google.com/maps/search/?api=1&query=Government%20Arts%20College%2C%20Udumalpet%2C%20Elaymuthur%20Pirivu%2C%20Udumalpet%2C%20Tiruppur%20District%2C%20Tamil%20Nadu%20642126', TRUE);

-- Seeding St. Joseph's College for Women
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000377', 'arts-tiruppur-st-josephs-college-for', 'St. Joseph''s College for Women', 'Arts & Science', 'Tiruppur', 'Tiruppur', 'Kangeyam Road, Tiruppur, Tamil Nadu 641604', NULL, 'N/A', 'Bharathiar University', 'https://stjosephscollegetirupur.com/', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000377', 11.1017979, 77.3531019, 'Tiruppur', 'https://www.google.com/maps/search/?api=1&query=St.%20Joseph%27s%20College%20for%20Women%2C%20Kangeyam%20Road%2C%20Tiruppur%2C%20Tamil%20Nadu%20641604', TRUE);

-- Seeding Government Arts and Science College, Kangeyam
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000378', 'arts-tiruppur-government-arts-and-science', 'Government Arts and Science College, Kangeyam', 'Arts & Science', 'Tiruppur District', 'Tiruppur', 'Kangeyam, Tiruppur District, Tamil Nadu 638108', NULL, 'N/A', 'Bharathiar University', 'https://tngasa.com/govt-arts-science-college-kangeyam/', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000378', 11.0626738, 77.636227, 'Tiruppur District', 'https://www.google.com/maps/search/?api=1&query=Government%20Arts%20and%20Science%20College%2C%20Kangeyam%2C%20Kangeyam%2C%20Tiruppur%20District%2C%20Tamil%20Nadu%20638108', TRUE);

-- Seeding Government Arts College (Autonomous), Salem
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000379', 'arts-salem-government-arts-college-autonomous', 'Government Arts College (Autonomous), Salem', 'Arts & Science', 'Salem', 'Salem', 'Cherry Road, Kumarasamypatty, Salem, Tamil Nadu 636007', 1857, 'NAAC A', 'Periyar University', 'https://collegedunia.com/college/1453-government-arts-college-salem', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000379', 11.663557, 78.1590823, 'Salem', 'https://www.google.com/maps/search/?api=1&query=Government%20Arts%20College%20%28Autonomous%29%2C%20Salem%2C%20Cherry%20Road%2C%20Kumarasamypatty%2C%20Salem%2C%20Tamil%20Nadu%20636007', TRUE);

-- Seeding Government Arts College for Women, Salem
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000380', 'arts-salem-government-arts-college-for', 'Government Arts College for Women, Salem', 'Arts & Science', 'Salem', 'Salem', 'Yercaud Main Road, Periyakollappatty, Salem, Tamil Nadu 636008', 1972, 'NAAC A', 'Periyar University', 'https://govtwomencollegeslm8.org/', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000380', 11.663557, 78.1590823, 'Salem', 'https://www.google.com/maps/search/?api=1&query=Government%20Arts%20College%20for%20Women%2C%20Salem%2C%20Yercaud%20Main%20Road%2C%20Periyakollappatty%2C%20Salem%2C%20Tamil%20Nadu%20636008', TRUE);

-- Seeding Vysya College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000381', 'arts-salem-vysya-college', 'Vysya College', 'Arts & Science', 'Salem', 'Salem', 'Ramakrishnapuram, Masinaickenpatty, Ayodhiyapattinam (Po.), Salem, Tamil Nadu 636103', NULL, 'NAAC Accredited', 'Periyar University', 'https://www.vysyainfo.in/', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000381', 11.6683334, 78.22264, 'Salem', 'https://www.google.com/maps/search/?api=1&query=Vysya%20College%2C%20Ramakrishnapuram%2C%20Masinaickenpatty%2C%20Ayodhiyapattinam%20%28Po.%29%2C%20Salem%2C%20Tamil%20Nadu%20636103', TRUE);

-- Seeding AVS College of Arts & Science
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000382', 'arts-salem-avs-college-of-arts', 'AVS College of Arts & Science', 'Arts & Science', 'Salem', 'Salem', 'Attur Main Road, Ramalingapuram, Salem, Tamil Nadu 636106', 1995, 'N/A', 'Periyar University', 'http://www.avscollege.ac.in', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000382', 11.658878, 78.128522, 'Salem', 'https://www.google.com/maps/search/?api=1&query=AVS%20College%20of%20Arts%20%26%20Science%2C%20Attur%20Main%20Road%2C%20Ramalingapuram%2C%20Salem%2C%20Tamil%20Nadu%20636106', TRUE);

-- Seeding Sona College of Arts and Science
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000383', 'arts-salem-sona-college-of-arts', 'Sona College of Arts and Science', 'Arts & Science', 'Salem', 'Salem', 'Junction Main Road, Salem, Tamil Nadu 636005', NULL, 'N/A', 'Periyar University', 'https://campuspro.co.in/colleges/13976/sona-college-of-arts-and-science-salem', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000383', 11.6745, 78.1214, 'Salem', 'https://www.google.com/maps/search/?api=1&query=Sona%20College%20of%20Arts%20and%20Science%2C%20Junction%20Main%20Road%2C%20Salem%2C%20Tamil%20Nadu%20636005', TRUE);

-- Seeding Padmavani Arts and Science College for Women
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000384', 'arts-salem-padmavani-arts-and-science', 'Padmavani Arts and Science College for Women', 'Arts & Science', 'Salem', 'Salem', 'Opp. Periyar University, Kottagoundampatti, Omalur Tk, Salem, Tamil Nadu 636011', NULL, 'N/A', 'Periyar University', 'https://padmavani.org/secretary_message.php', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000384', 11.676235, 78.155451, 'Salem', 'https://www.google.com/maps/search/?api=1&query=Padmavani%20Arts%20and%20Science%20College%20for%20Women%2C%20Opp.%20Periyar%20University%2C%20Kottagoundampatti%2C%20Omalur%20Tk%2C%20Salem%2C%20Tamil%20Nadu%20636011', TRUE);

-- Seeding Jairam Arts and Science College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000385', 'arts-salem-jairam-arts-and-science', 'Jairam Arts and Science College', 'Arts & Science', 'Salem', 'Salem', 'Near Bharathi Vidhyalaya Hr. Sec. School, Chinnathirupathi, Hastampatty, Salem, Tamil Nadu 636008', 2001, 'N/A', 'Periyar University', 'https://dial4college.com/college/jairam-arts-and-scinence-college-salem', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000385', 11.677294, 78.130444, 'Salem', 'https://www.google.com/maps/search/?api=1&query=Jairam%20Arts%20and%20Science%20College%2C%20Near%20Bharathi%20Vidhyalaya%20Hr.%20Sec.%20School%2C%20Chinnathirupathi%2C%20Hastampatty%2C%20Salem%2C%20Tamil%20Nadu%20636008', TRUE);

-- Seeding Government Arts College, Udhagamandalam (Autonomous)
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000386', 'arts-the-nilgiris-government-arts-college-udhagamandalam', 'Government Arts College, Udhagamandalam (Autonomous)', 'Arts & Science', 'The Nilgiris', 'The Nilgiris', 'Stone House Hill, Udhagamandalam, The Nilgiris, Tamil Nadu 643002', 1955, 'NAAC A', 'Bharathiar University', 'https://gacooty.ac.in/', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000386', 11.4119419, 76.7123932, 'The Nilgiris', 'https://www.google.com/maps/search/?api=1&query=Government%20Arts%20College%2C%20Udhagamandalam%20%28Autonomous%29%2C%20Stone%20House%20Hill%2C%20Udhagamandalam%2C%20The%20Nilgiris%2C%20Tamil%20Nadu%20643002', TRUE);

-- Seeding Providence College for Women, Coonoor
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000387', 'arts-the-nilgiris-providence-college-for-women', 'Providence College for Women, Coonoor', 'Arts & Science', 'The Nilgiris', 'The Nilgiris', 'Springfield Post, Bandhisola, Coonoor, The Nilgiris, Tamil Nadu 643104', 1966, 'NAAC Accredited', 'Bharathiar University', 'https://collegedunia.com/college/55626-providence-college-for-women-pcfw-coonoor', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000387', 11.396692, 76.698963, 'The Nilgiris', 'https://www.google.com/maps/search/?api=1&query=Providence%20College%20for%20Women%2C%20Coonoor%2C%20Springfield%20Post%2C%20Bandhisola%2C%20Coonoor%2C%20The%20Nilgiris%2C%20Tamil%20Nadu%20643104', TRUE);

-- Seeding Government Arts and Science College, Gudalur
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000388', 'arts-the-nilgiris-government-arts-and-science', 'Government Arts and Science College, Gudalur', 'Arts & Science', 'The Nilgiris', 'The Nilgiris', 'Amaikulam, Puliamparai Post, Gudalur, The Nilgiris, Tamil Nadu 643213', 2003, 'N/A', 'Bharathiar University', 'https://tngasa.com/government-arts-and-science-college-gudalur/', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000388', 10.7511627, 79.1143366, 'The Nilgiris', 'https://www.google.com/maps/search/?api=1&query=Government%20Arts%20and%20Science%20College%2C%20Gudalur%2C%20Amaikulam%2C%20Puliamparai%20Post%2C%20Gudalur%2C%20The%20Nilgiris%2C%20Tamil%20Nadu%20643213', TRUE);

-- Seeding Emerald Heights College for Women, Ooty
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000389', 'arts-the-nilgiris-emerald-heights-college-for', 'Emerald Heights College for Women, Ooty', 'Arts & Science', 'The Nilgiris', 'The Nilgiris', 'Fingerpost, Udhagamandalam, The Nilgiris, Tamil Nadu 643006', 1969, 'N/A', 'Bharathiar University', 'https://www.ehcfw.ac.in/', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000389', 11.4162267, 76.6744365, 'The Nilgiris', 'https://www.google.com/maps/search/?api=1&query=Emerald%20Heights%20College%20for%20Women%2C%20Ooty%2C%20Fingerpost%2C%20Udhagamandalam%2C%20The%20Nilgiris%2C%20Tamil%20Nadu%20643006', TRUE);

-- Seeding Nilgiri College of Arts and Science, Thaloor
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000390', 'arts-the-nilgiris-nilgiri-college-of-arts', 'Nilgiri College of Arts and Science, Thaloor', 'Arts & Science', 'The Nilgiris', 'The Nilgiris', 'Thaloor, Konnachal, The Nilgiris, Tamil Nadu 643239', 2012, 'N/A', 'Bharathiar University', 'https://www.nilgiricollege.ac.in/', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000390', 11.5848071, 76.2598352, 'The Nilgiris', 'https://www.google.com/maps/search/?api=1&query=Nilgiri%20College%20of%20Arts%20and%20Science%2C%20Thaloor%2C%20Thaloor%2C%20Konnachal%2C%20The%20Nilgiris%2C%20Tamil%20Nadu%20643239', TRUE);

-- Seeding Government Arts and Science College, Coonoor
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000391', 'arts-the-nilgiris-government-arts-and-science-coonoor', 'Government Arts and Science College, Coonoor', 'Arts & Science', 'The Nilgiris District', 'The Nilgiris', 'Coonoor, The Nilgiris District, Tamil Nadu 643101', NULL, 'N/A', 'Bharathiar University', 'https://tngasa.com/government-arts-and-science-college-coonoor/', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000391', 11.3482198, 76.7956641, 'The Nilgiris District', 'https://www.google.com/maps/search/?api=1&query=Government%20Arts%20and%20Science%20College%2C%20Coonoor%2C%20Coonoor%2C%20The%20Nilgiris%20District%2C%20Tamil%20Nadu%20643101', TRUE);

-- Seeding Arignar Anna Government Arts College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000392', 'arts-namakkal-arignar-anna-government-arts', 'Arignar Anna Government Arts College', 'Arts & Science', 'Namakkal', 'Namakkal', 'Mohanur Road, Namakkal, Tamil Nadu 637001', 1968, 'NAAC A', 'Periyar University', 'https://www.collegedunia.com/college/1454-arignar-anna-government-arts-college-namakkal', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000392', 11.9485, 79.5012, 'Namakkal', 'https://www.google.com/maps/search/?api=1&query=Arignar%20Anna%20Government%20Arts%20College%2C%20Mohanur%20Road%2C%20Namakkal%2C%20Tamil%20Nadu%20637001', TRUE);

-- Seeding K.S.R. College of Arts and Science (Autonomous)
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000393', 'arts-namakkal-ksr-college-of-arts', 'K.S.R. College of Arts and Science (Autonomous)', 'Arts & Science', 'Namakkal District', 'Namakkal', 'K.S.R. Kalvi Nagar, Tiruchengode, Namakkal District, Tamil Nadu 637215', 1995, 'NAAC A', 'Periyar University', 'https://www.ksrcas.edu.in/', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000393', 11.3541, 77.8212, 'Namakkal District', 'https://www.google.com/maps/search/?api=1&query=K.S.R.%20College%20of%20Arts%20and%20Science%20%28Autonomous%29%2C%20K.S.R.%20Kalvi%20Nagar%2C%20Tiruchengode%2C%20Namakkal%20District%2C%20Tamil%20Nadu%20637215', TRUE);

-- Seeding Muthayammal College of Arts and Science (Autonomous)
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000394', 'arts-namakkal-muthayammal-college-of-arts', 'Muthayammal College of Arts and Science (Autonomous)', 'Arts & Science', 'Namakkal District', 'Namakkal', 'Kamaraj Nagar, Rasipuram, Namakkal District, Tamil Nadu 637408', 1994, 'NAAC Accredited', 'Periyar University', 'https://www.muthayammal.in/', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000394', 11.4414308, 78.1499981, 'Namakkal District', 'https://www.google.com/maps/search/?api=1&query=Muthayammal%20College%20of%20Arts%20and%20Science%20%28Autonomous%29%2C%20Kamaraj%20Nagar%2C%20Rasipuram%2C%20Namakkal%20District%2C%20Tamil%20Nadu%20637408', TRUE);

-- Seeding Namakkal Kavignar Ramalingam Government Arts College for Women
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000395', 'arts-namakkal-namakkal-kavignar-ramalingam-government', 'Namakkal Kavignar Ramalingam Government Arts College for Women', 'Arts & Science', 'Namakkal', 'Namakkal', 'Trichy Main Road, Namakkal, Tamil Nadu 637001', 1969, 'N/A', 'Periyar University', 'https://collegedunia.com/college/1455-namakkal-kavignar-ramalingam-government-arts-college-for-women-namakkal', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000395', 11.2124465, 78.1720257, 'Namakkal', 'https://www.google.com/maps/search/?api=1&query=Namakkal%20Kavignar%20Ramalingam%20Government%20Arts%20College%20for%20Women%2C%20Trichy%20Main%20Road%2C%20Namakkal%2C%20Tamil%20Nadu%20637001', TRUE);

-- Seeding Vivekanandha College of Arts and Sciences for Women (VICAS)
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000396', 'arts-namakkal-vivekanandha-college-of-arts', 'Vivekanandha College of Arts and Sciences for Women (VICAS)', 'Arts & Science', 'Namakkal District', 'Namakkal', 'Elayampalayam, Tiruchengode, Namakkal District, Tamil Nadu 637205', NULL, 'N/A', 'Periyar University', 'https://vicas.org/', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000396', 11.3618723, 78.0154065, 'Namakkal District', 'https://www.google.com/maps/search/?api=1&query=Vivekanandha%20College%20of%20Arts%20and%20Sciences%20for%20Women%20%28VICAS%29%2C%20Elayampalayam%2C%20Tiruchengode%2C%20Namakkal%20District%2C%20Tamil%20Nadu%20637205', TRUE);

-- Seeding Selvamm Arts & Science College (Autonomous)
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000397', 'arts-salem-selvamm-arts-science-college', 'Selvamm Arts & Science College (Autonomous)', 'Arts & Science', 'Namakkal', 'Salem', 'Salem Road, Pappinaickenpatti Post, Namakkal, Tamil Nadu 637003', 2000, 'N/A', 'Periyar University', 'https://selvamm.ac.in/', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000397', 11.675371, 78.126934, 'Namakkal', 'https://www.google.com/maps/search/?api=1&query=Selvamm%20Arts%20%26%20Science%20College%20%28Autonomous%29%2C%20Salem%20Road%2C%20Pappinaickenpatti%20Post%2C%20Namakkal%2C%20Tamil%20Nadu%20637003', TRUE);

-- Seeding Mahendra Arts and Science College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000398', 'arts-namakkal-mahendra-arts-and-science', 'Mahendra Arts and Science College', 'Arts & Science', 'Namakkal District', 'Namakkal', 'Kalippatti, Tiruchengode Taluk, Namakkal District, Tamil Nadu 637501', NULL, 'N/A', 'Periyar University', 'https://mahendra.org/', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000398', 11.5112305, 78.0344287, 'Namakkal District', 'https://www.google.com/maps/search/?api=1&query=Mahendra%20Arts%20and%20Science%20College%2C%20Kalippatti%2C%20Tiruchengode%20Taluk%2C%20Namakkal%20District%2C%20Tamil%20Nadu%20637501', TRUE);

-- Seeding Kandaswami Kandar's College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000399', 'arts-namakkal-kandaswami-kandars-college', 'Kandaswami Kandar''s College', 'Arts & Science', 'Namakkal District', 'Namakkal', 'Velur, Namakkal District, Tamil Nadu 638182', 1962, 'N/A', 'Periyar University', 'https://kkcvelur.edu.in/', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000399', 11.1864537, 77.95902, 'Namakkal District', 'https://www.google.com/maps/search/?api=1&query=Kandaswami%20Kandar%27s%20College%2C%20Velur%2C%20Namakkal%20District%2C%20Tamil%20Nadu%20638182', TRUE);

-- Seeding Government Arts College for Men, Krishnagiri
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000400', 'arts-krishnagiri-government-arts-college-for', 'Government Arts College for Men, Krishnagiri', 'Arts & Science', 'Krishnagiri', 'Krishnagiri', 'Krishnagiri, Tamil Nadu 635001', NULL, 'N/A', 'Periyar University', 'https://www.gacmenkrishnagiri.org/', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000400', 12.5152075, 78.0093769, 'Krishnagiri', 'https://www.google.com/maps/search/?api=1&query=Government%20Arts%20College%20for%20Men%2C%20Krishnagiri%2C%20Krishnagiri%2C%20Tamil%20Nadu%20635001', TRUE);

-- Seeding Annai Sathiya Government Arts College for Women, Krishnagiri
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000401', 'arts-krishnagiri-annai-sathiya-government-arts', 'Annai Sathiya Government Arts College for Women, Krishnagiri', 'Arts & Science', 'Krishnagiri', 'Krishnagiri', 'Near District Sports Stadium, Krishnagiri, Tamil Nadu 635001', NULL, 'N/A', 'Periyar University', 'https://krishnagiri.nic.in/public-utility-category/colleges/', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000401', 12.524, 78.225857, 'Krishnagiri', 'https://www.google.com/maps/search/?api=1&query=Annai%20Sathiya%20Government%20Arts%20College%20for%20Women%2C%20Krishnagiri%2C%20Near%20District%20Sports%20Stadium%2C%20Krishnagiri%2C%20Tamil%20Nadu%20635001', TRUE);

-- Seeding Government Arts and Science College, Hosur
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000402', 'arts-krishnagiri-government-arts-and-science', 'Government Arts and Science College, Hosur', 'Arts & Science', 'Hosur', 'Krishnagiri', 'Midigarapalli Rd, Barath Nagar, Hosur, Tamil Nadu 635109', NULL, 'N/A', 'Periyar University', 'https://www.gaschosur.edu.in/', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000402', 12.535936, 78.213343, 'Hosur', 'https://www.google.com/maps/search/?api=1&query=Government%20Arts%20and%20Science%20College%2C%20Hosur%2C%20Midigarapalli%20Rd%2C%20Barath%20Nagar%2C%20Hosur%2C%20Tamil%20Nadu%20635109', TRUE);

-- Seeding Government Arts and Science College for Women, Bargur
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000403', 'arts-krishnagiri-government-arts-and-science-bargur', 'Government Arts and Science College for Women, Bargur', 'Arts & Science', 'Krishnagiri District', 'Krishnagiri', 'Bargur, Krishnagiri District, Tamil Nadu 635104', 1994, 'N/A', 'Periyar University', 'http://www.gascwbgr.org/', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000403', 12.5425826, 78.3567173, 'Krishnagiri District', 'https://www.google.com/maps/search/?api=1&query=Government%20Arts%20and%20Science%20College%20for%20Women%2C%20Bargur%2C%20Bargur%2C%20Krishnagiri%20District%2C%20Tamil%20Nadu%20635104', TRUE);

-- Seeding M.G.R. College of Arts and Science, Hosur
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000404', 'arts-krishnagiri-mgr-college-of-arts', 'M.G.R. College of Arts and Science, Hosur', 'Arts & Science', 'Krishnagiri District', 'Krishnagiri', 'Dr. M.G.R. Nagar, Hosur, Krishnagiri District, Tamil Nadu 635109', 1988, 'NAAC A', 'Periyar University', 'https://mgrcollege.ac.in/', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000404', 12.529117, 78.231838, 'Krishnagiri District', 'https://www.google.com/maps/search/?api=1&query=M.G.R.%20College%20of%20Arts%20and%20Science%2C%20Hosur%2C%20Dr.%20M.G.R.%20Nagar%2C%20Hosur%2C%20Krishnagiri%20District%2C%20Tamil%20Nadu%20635109', TRUE);

-- Seeding Sri Vijay Vidyalaya College of Arts & Science, Bargur
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000405', 'arts-krishnagiri-sri-vijay-vidyalaya-college', 'Sri Vijay Vidyalaya College of Arts & Science, Bargur', 'Arts & Science', 'Krishnagiri District', 'Krishnagiri', 'Kandhikuppam, Bargur, Krishnagiri District, Tamil Nadu 635108', 2009, 'N/A', 'Periyar University', 'https://www.svvcaskgi.com/', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000405', 12.5434046, 78.3109943, 'Krishnagiri District', 'https://www.google.com/maps/search/?api=1&query=Sri%20Vijay%20Vidyalaya%20College%20of%20Arts%20%26%20Science%2C%20Bargur%2C%20Kandhikuppam%2C%20Bargur%2C%20Krishnagiri%20District%2C%20Tamil%20Nadu%20635108', TRUE);

-- Seeding Gonzaga College of Arts and Science for Women, Elathagiri
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000406', 'arts-krishnagiri-gonzaga-college-of-arts', 'Gonzaga College of Arts and Science for Women, Elathagiri', 'Arts & Science', 'Krishnagiri District', 'Krishnagiri', 'Kathampallam, Elathagiri, Krishnagiri District, Tamil Nadu 635108', 2009, 'N/A', 'Periyar University', 'https://gonzagacollege.edu.in/', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000406', 12.539214, 78.221856, 'Krishnagiri District', 'https://www.google.com/maps/search/?api=1&query=Gonzaga%20College%20of%20Arts%20and%20Science%20for%20Women%2C%20Elathagiri%2C%20Kathampallam%2C%20Elathagiri%2C%20Krishnagiri%20District%2C%20Tamil%20Nadu%20635108', TRUE);

-- Seeding Krishna Arts and Science College, Kattinayanapalli
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000407', 'arts-krishnagiri-krishna-arts-and-science', 'Krishna Arts and Science College, Kattinayanapalli', 'Arts & Science', 'Krishnagiri', 'Krishnagiri', 'Kattinayanapalli, Near Govt. Arts College, Krishnagiri, Tamil Nadu 635001', 2005, 'N/A', 'Periyar University', 'https://www.krishnacas.com/', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000407', 12.541003, 78.212067, 'Krishnagiri', 'https://www.google.com/maps/search/?api=1&query=Krishna%20Arts%20and%20Science%20College%2C%20Kattinayanapalli%2C%20Kattinayanapalli%2C%20Near%20Govt.%20Arts%20College%2C%20Krishnagiri%2C%20Tamil%20Nadu%20635001', TRUE);

-- Seeding Erode Arts and Science College (Autonomous)
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000408', 'arts-erode-erode-arts-and-science', 'Erode Arts and Science College (Autonomous)', 'Arts & Science', 'Erode', 'Erode', '#205, Chennimalai Road, Rangampalayam, Erode, Tamil Nadu 638009', 1972, 'NAAC A', 'Bharathiar University', 'http://www.easc.ac.in/', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000408', 11.3002956, 77.6984443, 'Erode', 'https://www.google.com/maps/search/?api=1&query=Erode%20Arts%20and%20Science%20College%20%28Autonomous%29%2C%20%23205%2C%20Chennimalai%20Road%2C%20Rangampalayam%2C%20Erode%2C%20Tamil%20Nadu%20638009', TRUE);

-- Seeding Kongu Arts and Science College (Autonomous)
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000409', 'arts-erode-kongu-arts-and-science', 'Kongu Arts and Science College (Autonomous)', 'Arts & Science', 'Erode', 'Erode', 'Kathirampatti Post, Nanjanapuram, Erode, Tamil Nadu 638107', NULL, 'N/A', 'Bharathiar University', 'https://kasc.ac.in/', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000409', 11.322237, 77.703006, 'Erode', 'https://www.google.com/maps/search/?api=1&query=Kongu%20Arts%20and%20Science%20College%20%28Autonomous%29%2C%20Kathirampatti%20Post%2C%20Nanjanapuram%2C%20Erode%2C%20Tamil%20Nadu%20638107', TRUE);

-- Seeding Vellalar College for Women (Autonomous)
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000410', 'arts-erode-vellalar-college-for-women', 'Vellalar College for Women (Autonomous)', 'Arts & Science', 'P.O. Erode', 'Erode', 'Maruthi Nagar, Thindal, P.O. Erode, Tamil Nadu 638012', 1970, 'N/A', 'Bharathiar University', 'https://www.vcw.ac.in/', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000410', 11.3124, 77.7123, 'P.O. Erode', 'https://www.google.com/maps/search/?api=1&query=Vellalar%20College%20for%20Women%20%28Autonomous%29%2C%20Maruthi%20Nagar%2C%20Thindal%2C%20P.O.%20Erode%2C%20Tamil%20Nadu%20638012', TRUE);

-- Seeding Gobi Arts and Science College (Autonomous)
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000411', 'arts-erode-gobi-arts-and-science', 'Gobi Arts and Science College (Autonomous)', 'Arts & Science', 'Erode District', 'Erode', 'Karattadipalayam Post, Gobichettipalayam, Erode District, Tamil Nadu 638453', 1968, 'N/A', 'Bharathiar University', 'https://www.gascgobi.ac.in/', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000411', 11.4492046, 77.4031518, 'Erode District', 'https://www.google.com/maps/search/?api=1&query=Gobi%20Arts%20and%20Science%20College%20%28Autonomous%29%2C%20Karattadipalayam%20Post%2C%20Gobichettipalayam%2C%20Erode%20District%2C%20Tamil%20Nadu%20638453', TRUE);

-- Seeding Sri Vasavi College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000412', 'arts-erode-sri-vasavi-college', 'Sri Vasavi College', 'Arts & Science', 'Erode', 'Erode', 'Vasavi College Post, Erode, Tamil Nadu 638316', 1967, 'N/A', 'Bharathiar University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000412', 11.331275, 77.698743, 'Erode', 'https://www.google.com/maps/search/?api=1&query=Sri%20Vasavi%20College%2C%20Vasavi%20College%20Post%2C%20Erode%2C%20Tamil%20Nadu%20638316', TRUE);

-- Seeding Chikkaiah Naicker College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000413', 'arts-erode-chikkaiah-naicker-college', 'Chikkaiah Naicker College', 'Arts & Science', 'Erode', 'Erode', 'Veerappanchatram, Erode, Tamil Nadu 638004', NULL, 'N/A', 'Bharathiar University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000413', 11.325663, 77.735053, 'Erode', 'https://www.google.com/maps/search/?api=1&query=Chikkaiah%20Naicker%20College%2C%20Veerappanchatram%2C%20Erode%2C%20Tamil%20Nadu%20638004', TRUE);

-- Seeding Nandha Arts and Science College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000414', 'arts-erode-nandha-arts-and-science', 'Nandha Arts and Science College', 'Arts & Science', 'Erode', 'Erode', 'Perundurai Main Road, Erode, Tamil Nadu 638052', NULL, 'N/A', 'Bharathiar University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000414', 11.326178, 77.721137, 'Erode', 'https://www.google.com/maps/search/?api=1&query=Nandha%20Arts%20and%20Science%20College%2C%20Perundurai%20Main%20Road%2C%20Erode%2C%20Tamil%20Nadu%20638052', TRUE);

-- Seeding Bharathidasan College of Arts and Science
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000415', 'arts-erode-bharathidasan-college-of-arts', 'Bharathidasan College of Arts and Science', 'Arts & Science', 'Erode', 'Erode', 'Ellispettai, Pallapalayam, Erode, Tamil Nadu 638116', NULL, 'N/A', 'Bharathiar University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000415', 11.322187, 77.728873, 'Erode', 'https://www.google.com/maps/search/?api=1&query=Bharathidasan%20College%20of%20Arts%20and%20Science%2C%20Ellispettai%2C%20Pallapalayam%2C%20Erode%2C%20Tamil%20Nadu%20638116', TRUE);

-- Seeding PSG College of Arts and Science (Autonomous)
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000416', 'arts-coimbatore-psg-college-of-arts', 'PSG College of Arts and Science (Autonomous)', 'Arts & Science', 'Coimbatore', 'Coimbatore', 'Civil Aerodrome Post, Avinashi Road, Coimbatore, Tamil Nadu 641014', 1947, 'NAAC A++', 'Bharathiar University', 'https://www.psgcas.ac.in/', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000416', 11.0326883, 77.0345773, 'Coimbatore', 'https://www.google.com/maps/search/?api=1&query=PSG%20College%20of%20Arts%20and%20Science%20%28Autonomous%29%2C%20Civil%20Aerodrome%20Post%2C%20Avinashi%20Road%2C%20Coimbatore%2C%20Tamil%20Nadu%20641014', TRUE);

-- Seeding Sri Krishna Arts and Science College (Autonomous)
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000417', 'arts-coimbatore-sri-krishna-arts-and', 'Sri Krishna Arts and Science College (Autonomous)', 'Arts & Science', 'Coimbatore', 'Coimbatore', 'Kuniamuthur, Coimbatore, Tamil Nadu 641008', 1997, 'NAAC A+', 'Bharathiar University', 'https://www.skasc.ac.in/', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000417', 10.9378137, 76.9590823, 'Coimbatore', 'https://www.google.com/maps/search/?api=1&query=Sri%20Krishna%20Arts%20and%20Science%20College%20%28Autonomous%29%2C%20Kuniamuthur%2C%20Coimbatore%2C%20Tamil%20Nadu%20641008', TRUE);

-- Seeding Kongunadu Arts and Science College (Autonomous)
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000418', 'arts-coimbatore-kongunadu-arts-and-science', 'Kongunadu Arts and Science College (Autonomous)', 'Arts & Science', 'Coimbatore', 'Coimbatore', 'G.N. Mills Post, Coimbatore, Tamil Nadu 641029', 1973, 'NAAC A+', 'Bharathiar University', 'https://www.kongunaducollege.ac.in/', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000418', 11.0599857, 76.9483963, 'Coimbatore', 'https://www.google.com/maps/search/?api=1&query=Kongunadu%20Arts%20and%20Science%20College%20%28Autonomous%29%2C%20G.N.%20Mills%20Post%2C%20Coimbatore%2C%20Tamil%20Nadu%20641029', TRUE);

-- Seeding Dr. N.G.P. Arts and Science College (Autonomous)
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000419', 'arts-coimbatore-dr-ngp-arts-and', 'Dr. N.G.P. Arts and Science College (Autonomous)', 'Arts & Science', 'Coimbatore', 'Coimbatore', 'Dr. N.G.P. Nagar, Kalapatti Road, Coimbatore, Tamil Nadu 641048', 1997, 'NAAC A+', 'Bharathiar University', 'https://www.drngpasc.ac.in/', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000419', 11.0613001, 77.034357, 'Coimbatore', 'https://www.google.com/maps/search/?api=1&query=Dr.%20N.G.P.%20Arts%20and%20Science%20College%20%28Autonomous%29%2C%20Dr.%20N.G.P.%20Nagar%2C%20Kalapatti%20Road%2C%20Coimbatore%2C%20Tamil%20Nadu%20641048', TRUE);

-- Seeding PSGR Krishnammal College for Women (Autonomous)
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000420', 'arts-coimbatore-psgr-krishnammal-college-for', 'PSGR Krishnammal College for Women (Autonomous)', 'Arts & Science', 'Coimbatore', 'Coimbatore', 'Peelamedu, Coimbatore, Tamil Nadu 641004', 1956, 'NAAC A++', 'Bharathiar University', 'https://www.psgrkcw.ac.in/', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000420', 11.027466, 77.006984, 'Coimbatore', 'https://www.google.com/maps/search/?api=1&query=PSGR%20Krishnammal%20College%20for%20Women%20%28Autonomous%29%2C%20Peelamedu%2C%20Coimbatore%2C%20Tamil%20Nadu%20641004', TRUE);

-- Seeding Sri Ramakrishna College of Arts and Science (Autonomous)
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000421', 'arts-coimbatore-sri-ramakrishna-college-of', 'Sri Ramakrishna College of Arts and Science (Autonomous)', 'Arts & Science', 'Coimbatore', 'Coimbatore', 'Nava India, Avinashi Road, Coimbatore, Tamil Nadu 641006', 1987, 'NAAC A', 'Bharathiar University', 'https://www.srcas.ac.in/', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000421', 11.012328, 76.960809, 'Coimbatore', 'https://www.google.com/maps/search/?api=1&query=Sri%20Ramakrishna%20College%20of%20Arts%20and%20Science%20%28Autonomous%29%2C%20Nava%20India%2C%20Avinashi%20Road%2C%20Coimbatore%2C%20Tamil%20Nadu%20641006', TRUE);

-- Seeding Hindusthan College of Arts and Science
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000422', 'arts-coimbatore-hindusthan-college-of-arts', 'Hindusthan College of Arts and Science', 'Arts & Science', 'Coimbatore', 'Coimbatore', 'Hindusthan Gardens, Behind Avanthi Petrol Bunk, Pollachi Highway, Coimbatore, Tamil Nadu 641032', 1998, 'NAAC A', 'Bharathiar University', 'https://www.hicas.ac.in/', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000422', 11.032076, 76.95853, 'Coimbatore', 'https://www.google.com/maps/search/?api=1&query=Hindusthan%20College%20of%20Arts%20and%20Science%2C%20Hindusthan%20Gardens%2C%20Behind%20Avanthi%20Petrol%20Bunk%2C%20Pollachi%20Highway%2C%20Coimbatore%2C%20Tamil%20Nadu%20641032', TRUE);

-- Seeding Rathinam College of Arts and Science (Autonomous)
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000423', 'arts-coimbatore-rathinam-college-of-arts', 'Rathinam College of Arts and Science (Autonomous)', 'Arts & Science', 'Coimbatore', 'Coimbatore', 'Rathinam Techzone, Pollachi Road, Eachanari, Coimbatore, Tamil Nadu 641021', NULL, 'NAAC A', 'Bharathiar University', 'https://www.rathinamcollege.edu.in/', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000423', 11.027243, 76.957564, 'Coimbatore', 'https://www.google.com/maps/search/?api=1&query=Rathinam%20College%20of%20Arts%20and%20Science%20%28Autonomous%29%2C%20Rathinam%20Techzone%2C%20Pollachi%20Road%2C%20Eachanari%2C%20Coimbatore%2C%20Tamil%20Nadu%20641021', TRUE);

-- Seeding Arignar Anna Government Arts College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000424', 'arts-villupuram-arignar-anna-government-arts', 'Arignar Anna Government Arts College', 'Arts & Science', 'Villupuram', 'Villupuram', 'College Road, SVS Avenue, Villupuram, Tamil Nadu 605602', NULL, 'N/A', 'Thiruvalluvar University', 'https://www.aagacvpm.edu.in/', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000424', 11.9485, 79.5012, 'Villupuram', 'https://www.google.com/maps/search/?api=1&query=Arignar%20Anna%20Government%20Arts%20College%2C%20College%20Road%2C%20SVS%20Avenue%2C%20Villupuram%2C%20Tamil%20Nadu%20605602', TRUE);

-- Seeding Theivanai Ammal College for Women (Autonomous)
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000425', 'arts-villupuram-theivanai-ammal-college-for', 'Theivanai Ammal College for Women (Autonomous)', 'Arts & Science', 'Villupuram', 'Villupuram', 'Trichy Trunk Road, Villupuram, Tamil Nadu 605602', NULL, 'N/A', 'Thiruvalluvar University / Annamalai University', 'https://www.tacw.in/', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000425', 11.9284, 79.4954, 'Villupuram', 'https://www.google.com/maps/search/?api=1&query=Theivanai%20Ammal%20College%20for%20Women%20%28Autonomous%29%2C%20Trichy%20Trunk%20Road%2C%20Villupuram%2C%20Tamil%20Nadu%20605602', TRUE);

-- Seeding E. S. Arts and Science College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000426', 'arts-villupuram-e-s-arts-and', 'E. S. Arts and Science College', 'Arts & Science', 'Villupuram', 'Villupuram', 'R.S. No: 355/1, Ellischatram Road, Vazhudhareddy Village, Kandamanadi Post, Villupuram, Tamil Nadu 605401', NULL, 'N/A', 'Thiruvalluvar University', 'https://esasc.in/', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000426', 11.9421, 79.5214, 'Villupuram', 'https://www.google.com/maps/search/?api=1&query=E.%20S.%20Arts%20and%20Science%20College%2C%20R.S.%20No%3A%20355/1%2C%20Ellischatram%20Road%2C%20Vazhudhareddy%20Village%2C%20Kandamanadi%20Post%2C%20Villupuram%2C%20Tamil%20Nadu%20605401', TRUE);

-- Seeding Dr. R.K. Shanmugam College of Arts and Science
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000427', 'arts-villupuram-dr-rk-shanmugam-college', 'Dr. R.K. Shanmugam College of Arts and Science', 'Arts & Science', 'Kallakurichi / Villupuram Region', 'Villupuram', 'Attur Main Road, Indili, Kallakurichi / Villupuram Region, Tamil Nadu 606213', NULL, 'N/A', 'Annamalai University (Permanently Affiliated)', 'https://rkscollege.com/', TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000427', 11.7285, 78.9624, 'Kallakurichi / Villupuram Region', 'https://www.google.com/maps/search/?api=1&query=Dr.%20R.K.%20Shanmugam%20College%20of%20Arts%20and%20Science%2C%20Attur%20Main%20Road%2C%20Indili%2C%20Kallakurichi%20/%20Villupuram%20Region%2C%20Tamil%20Nadu%20606213', TRUE);

-- Seeding Thirukovilur College of Arts and Science
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000428', 'arts-villupuram-thirukovilur-college-of-arts', 'Thirukovilur College of Arts and Science', 'Arts & Science', 'Villupuram District', 'Villupuram', 'Arul Nagar, Keelathalanur, Tirukoilur, Villupuram District, Tamil Nadu 605757', 1999, 'N/A', 'Annamalai University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000428', 11.9612, 79.2012, 'Villupuram District', 'https://www.google.com/maps/search/?api=1&query=Thirukovilur%20College%20of%20Arts%20and%20Science%2C%20Arul%20Nagar%2C%20Keelathalanur%2C%20Tirukoilur%2C%20Villupuram%20District%2C%20Tamil%20Nadu%20605757', TRUE);

-- Seeding Government Arts and Science College, Thiruvennainallur
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000429', 'arts-villupuram-government-arts-and-science', 'Government Arts and Science College, Thiruvennainallur', 'Arts & Science', 'Villupuram District', 'Villupuram', 'Thiruvennainallur, Villupuram District, Tamil Nadu 607203', NULL, 'N/A', 'Annamalai University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000429', 11.8754, 79.4812, 'Villupuram District', 'https://www.google.com/maps/search/?api=1&query=Government%20Arts%20and%20Science%20College%2C%20Thiruvennainallur%2C%20Thiruvennainallur%2C%20Villupuram%20District%2C%20Tamil%20Nadu%20607203', TRUE);

-- Seeding Joseph Arts and Science College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000430', 'arts-villupuram-joseph-arts-and-science', 'Joseph Arts and Science College', 'Arts & Science', 'Villupuram District', 'Villupuram', 'Thirunavalur, Mandhakarai, Villupuram District, Tamil Nadu 607204', NULL, 'N/A', 'Thiruvalluvar University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000430', 11.7512, 79.4214, 'Villupuram District', 'https://www.google.com/maps/search/?api=1&query=Joseph%20Arts%20and%20Science%20College%2C%20Thirunavalur%2C%20Mandhakarai%2C%20Villupuram%20District%2C%20Tamil%20Nadu%20607204', TRUE);

-- Seeding Swami Vivekananda Arts and Science College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000431', 'arts-villupuram-swami-vivekananda-arts-and', 'Swami Vivekananda Arts and Science College', 'Arts & Science', 'Villupuram District', 'Villupuram', 'Mundiyampakkam, Villupuram District, Tamil Nadu 605202', NULL, 'N/A', 'Thiruvalluvar University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000431', 11.9785, 79.4912, 'Villupuram District', 'https://www.google.com/maps/search/?api=1&query=Swami%20Vivekananda%20Arts%20and%20Science%20College%2C%20Mundiyampakkam%2C%20Villupuram%20District%2C%20Tamil%20Nadu%20605202', TRUE);

-- Seeding Alagappa University (Cuddalore Campus)
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000432', 'arts-cuddalore-alagappa', 'Alagappa University (Cuddalore Campus)', 'Arts & Science', 'Cuddalore', 'Cuddalore', 'Nethaji Road, Manjakkuppam, Cuddalore, Tamil Nadu', NULL, 'N/A', 'Alagappa University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000432', 11.7512, 79.7624, 'Cuddalore', 'https://www.google.com/maps/search/?api=1&query=Alagappa+University+Nethaji+Road+Manjakkuppam+Cuddalore', TRUE);

-- Seeding B.Padmanaban Jayanthimala College Of Arts & Science
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000433', 'arts-cuddalore-padmanaban', 'B.Padmanaban Jayanthimala College Of Arts & Science', 'Arts & Science', 'Srimushnam', 'Cuddalore', 'Kozhai Nizangam, Srimushnam, Cuddalore, Tamil Nadu', NULL, 'N/A', 'Thiruvalluvar University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000433', 11.3986, 79.4092, 'Cuddalore', 'https://www.google.com/maps/search/?api=1&query=B.Padmanaban+Jayanthimala+College+Of+Arts+Science+Srimushnam', TRUE);

-- Seeding St. Joseph''s College Of Arts & Science
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000434', 'arts-cuddalore-st-josephs', 'St. Joseph''s College Of Arts & Science', 'Arts & Science', 'Cuddalore', 'Cuddalore', 'Main Road, Manjakkuppam, Cuddalore, Tamil Nadu 607001', 1991, 'NAAC A', 'Annamalai University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000434', 11.7586, 79.7692, 'Cuddalore', 'https://www.google.com/maps/search/?api=1&query=St.+Josephs+College+Of+Arts+Science+Cuddalore', TRUE);

-- Seeding Periyar Arts College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000435', 'arts-cuddalore-periyar', 'Periyar Arts College', 'Arts & Science', 'Cuddalore', 'Cuddalore', 'Silver Beach Road, Near Devanampattinam, Cuddalore, Tamil Nadu 607001', 1964, 'N/A', 'Annamalai University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000435', 11.7450, 79.7820, 'Cuddalore', 'https://www.google.com/maps/search/?api=1&query=Periyar+Arts+College+Cuddalore', TRUE);

-- Seeding Sri Raghavendra Arts And Science College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000436', 'arts-cuddalore-raghavendra', 'Sri Raghavendra Arts And Science College', 'Arts & Science', 'Killai', 'Cuddalore', 'East Coast Road, Killai, Cuddalore, Tamil Nadu 608102', NULL, 'N/A', 'Annamalai University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000436', 11.4691, 79.7744, 'Cuddalore', 'https://www.google.com/maps/search/?api=1&query=Sri+Raghavendra+Arts+And+Science+College+Killai', TRUE);

-- Seeding Thiruvalluvar Arts & Science College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000437', 'arts-cuddalore-thiruvalluvar-kurinjipadi', 'Thiruvalluvar Arts & Science College', 'Arts & Science', 'Kurinjipadi', 'Cuddalore', 'Paacharapalayam Main Road, Kurinjipadi, Cuddalore, Tamil Nadu 607302', NULL, 'N/A', 'Annamalai University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000437', 11.5684, 79.5960, 'Cuddalore', 'https://www.google.com/maps/search/?api=1&query=Thiruvalluvar+Arts+Science+College+Kurinjipadi', TRUE);

-- Seeding Krishnasamy College Of Science & Arts
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000438', 'arts-cuddalore-krishnasamy-varakalpattu', 'Krishnasamy College Of Science & Arts', 'Arts & Science', 'Varakalpattu', 'Cuddalore', 'Nellikuppam High Road, S Kumarapuram, Varakalpattu, Cuddalore, Tamil Nadu 607109', NULL, 'N/A', 'Annamalai University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000438', 11.7610, 79.7120, 'Cuddalore', 'https://www.google.com/maps/search/?api=1&query=Krishnasamy+College+Of+Science+Arts+Varakalpattu', TRUE);

-- Seeding Government Arts And Science College, Perumulai
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000439', 'arts-cuddalore-govt-perumulai', 'Government Arts And Science College, Perumulai', 'Arts & Science', 'Perumulai', 'Cuddalore', 'Perumulai Road, Perumulai, Cuddalore, Tamil Nadu 608701', NULL, 'N/A', 'Annamalai University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000439', 11.5300, 79.1800, 'Cuddalore', 'https://www.google.com/maps/search/?api=1&query=Government+Arts+And+Science+College+Perumulai', TRUE);

-- Seeding Dr S Ramadoss Arts & Science College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000440', 'arts-cuddalore-ramadoss', 'Dr S Ramadoss Arts & Science College', 'Arts & Science', 'Viruddhachalam', 'Cuddalore', 'Vijayamanagaram, Viruddhachalam, Cuddalore, Tamil Nadu 606104', NULL, 'N/A', 'Thiruvalluvar University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000440', 11.5034, 79.3242, 'Cuddalore', 'https://www.google.com/maps/search/?api=1&query=Dr+S+Ramadoss+Arts+Science+College+Viruddhachalam', TRUE);

-- Seeding Mercy Arts and Science College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000441', 'arts-cuddalore-mercy', 'Mercy Arts and Science College', 'Arts & Science', 'Nanjalur', 'Cuddalore', 'Elanagur Road, Nanjalur, Cuddalore, Tamil Nadu 608302', NULL, 'N/A', 'Annamalai University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000441', 11.4312, 79.6204, 'Cuddalore', 'https://www.google.com/maps/search/?api=1&query=Mercy+Arts+and+Science+College+Nanjalur', TRUE);

-- Seeding Sree Bhavani Arts and Science College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000442', 'arts-cuddalore-bhavani', 'Sree Bhavani Arts and Science College', 'Arts & Science', 'Kandapankurichi', 'Cuddalore', 'Kandapankurichi, Cuddalore, Tamil Nadu 606110', NULL, 'N/A', 'Annamalai University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000442', 11.5034, 79.3242, 'Cuddalore', 'https://www.google.com/maps/search/?api=1&query=Sree+Bhavani+Arts+and+Science+College+Kandapankurichi', TRUE);

-- Seeding Krishnasamy College Of Arts & Management For Women
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000443', 'arts-cuddalore-krishnasamy-women', 'Krishnasamy College Of Arts & Management For Women', 'Arts & Science', 'Cuddalore', 'Cuddalore', 'S.Kumarapuram, Manjakkuppam, Cuddalore, Tamil Nadu 607001', NULL, 'N/A', 'Annamalai University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000443', 11.7510, 79.7620, 'Cuddalore', 'https://www.google.com/maps/search/?api=1&query=Krishnasamy+College+Of+Arts+Management+For+Women+Cuddalore', TRUE);

-- Seeding Npv Arts And Science College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000444', 'arts-cuddalore-npv', 'Npv Arts And Science College', 'Arts & Science', 'Srimushnam', 'Cuddalore', 'Thenpathi, Srimushnam, Cuddalore, Tamil Nadu 608703', NULL, 'N/A', 'Thiruvalluvar University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000444', 11.3986, 79.4092, 'Cuddalore', 'https://www.google.com/maps/search/?api=1&query=Npv+Arts+And+Science+College+Srimushnam', TRUE);

-- Seeding Thiruvallur Arts & Sciences College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000445', 'arts-cuddalore-thiruvallur-sciences', 'Thiruvallur Arts & Sciences College', 'Arts & Science', 'Kurinjipadi', 'Cuddalore', '5th Street, Kurinjipadi, Cuddalore, Tamil Nadu 607302', NULL, 'N/A', 'Thiruvalluvar University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000445', 11.5684, 79.5960, 'Cuddalore', 'https://www.google.com/maps/search/?api=1&query=Thiruvallur+Arts+Sciences+College+Kurinjipadi', TRUE);

-- Seeding Aries Arts And Science College For Women
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000446', 'arts-cuddalore-aries-women', 'Aries Arts And Science College For Women', 'Arts & Science', 'Vadalur', 'Cuddalore', 'Near Karunkuzhi, Vadalur, Cuddalore, Tamil Nadu 607303', NULL, 'N/A', 'Thiruvalluvar University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000446', 11.5620, 79.5440, 'Cuddalore', 'https://www.google.com/maps/search/?api=1&query=Aries+Arts+And+Science+College+For+Women+Vadalur', TRUE);

-- Seeding Shree Raghavendra Arts And Science College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000447', 'arts-cuddalore-raghavendra-chidambaram', 'Shree Raghavendra Arts And Science College', 'Arts & Science', 'Chidambaram', 'Cuddalore', 'NH 45A, Chidambaram, Sathapadi, Cuddalore, Tamil Nadu 608201', NULL, 'N/A', 'Annamalai University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000447', 11.3989, 79.6954, 'Cuddalore', 'https://www.google.com/maps/search/?api=1&query=Shree+Raghavendra+Arts+And+Science+College+Chidambaram', TRUE);

-- Seeding Jawaharlal Nehru College For Women
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000448', 'arts-cuddalore-jawaharlal-nehru-women', 'Jawaharlal Nehru College For Women', 'Arts & Science', 'Pali', 'Cuddalore', 'Grand South Trunk Road, Near Ulundurpet, Pali, Cuddalore, Tamil Nadu', NULL, 'N/A', 'Thiruvalluvar University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000448', 11.6888, 79.2882, 'Cuddalore', 'https://www.google.com/maps/search/?api=1&query=Jawaharlal+Nehru+College+For+Women+Pali', TRUE);

-- Seeding Vallalar Arts And Science College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000449', 'arts-cuddalore-vallalar', 'Vallalar Arts And Science College', 'Arts & Science', 'Vadalur', 'Cuddalore', 'Neyveli Main Road, Vadalur, Cuddalore, Tamil Nadu 607303', NULL, 'N/A', 'Thiruvalluvar University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000449', 11.5620, 79.5440, 'Cuddalore', 'https://www.google.com/maps/search/?api=1&query=Vallalar+Arts+And+Science+College+Vadalur', TRUE);

-- Seeding Bharathidasan University Study Centre
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000450', 'arts-cuddalore-bharathidasan-univ-centre', 'Bharathidasan University Study Centre', 'Arts & Science', 'Cuddalore', 'Cuddalore', 'Subbaraya Chetty Street, Opp Darling Electronics, Thirupapuliyur, Cuddalore, Tamil Nadu 607002', NULL, 'N/A', 'Bharathidasan University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000450', 11.7480, 79.7714, 'Cuddalore', 'https://www.google.com/maps/search/?api=1&query=Bharathidasan+University+Thirupapuliyur+Cuddalore', TRUE);

-- Seeding Thiru Kolanjiappar Government Arts College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000451', 'arts-cuddalore-thiru-kolanjiappar-govt', 'Thiru Kolanjiappar Government Arts College', 'Arts & Science', 'Virudhachalam', 'Cuddalore', 'Virudhachalam, Vadakkumangudi, Cuddalore, Tamil Nadu 606001', NULL, 'N/A', 'Annamalai University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000451', 11.5034, 79.3242, 'Cuddalore', 'https://www.google.com/maps/search/?api=1&query=Thiru+Kolanjiappar+Government+Arts+College+Virudhachalam', TRUE);

-- Seeding Sri Arumugam Arts & Science College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000452', 'arts-cuddalore-arumugam', 'Sri Arumugam Arts & Science College', 'Arts & Science', 'Toludur', 'Cuddalore', 'Toludur, Cuddalore, Tamil Nadu 606303', NULL, 'N/A', 'Thiruvalluvar University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000452', 11.4280, 78.9880, 'Cuddalore', 'https://www.google.com/maps/search/?api=1&query=Sri+Arumugam+Arts+Science+College+Toludur', TRUE);

-- Seeding Rajiv Gandhi Arts And Science College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000453', 'arts-cuddalore-rajiv-gandhi-pondicherry', 'Rajiv Gandhi Arts And Science College', 'Arts & Science', 'Thavalakuppam', 'Pondicherry', 'Thavalakuppam, Pondicherry 605007', NULL, 'N/A', 'Pondicherry University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000453', 11.8906, 79.8028, 'Pondicherry', 'https://www.google.com/maps/search/?api=1&query=Rajiv+Gandhi+Arts+And+Science+College+Thavalakuppam', TRUE);

-- Seeding Bharathiar Palkalaikoodam
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000454', 'arts-cuddalore-bharathiar-palkalaikoodam', 'Bharathiar Palkalaikoodam', 'Arts & Science', 'Ariyankuppam', 'Pondicherry', 'Cuddalore Main Road, Ariyankuppam, Pondicherry 605007', NULL, 'N/A', 'Pondicherry University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000454', 11.8980, 79.8010, 'Pondicherry', 'https://www.google.com/maps/search/?api=1&query=bharathiar+palkalaikoodam+Ariyankuppam', TRUE);

-- Seeding Achariya Arts & Science College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000455', 'arts-cuddalore-achariya', 'Achariya Arts & Science College', 'Arts & Science', 'Kanuvapet', 'Pondicherry', 'Uruvaiyar Road, Achariyapuram, Kanuvapet, Villianur, Pondicherry 605110', NULL, 'N/A', 'Pondicherry University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000455', 11.9080, 79.7820, 'Pondicherry', 'https://www.google.com/maps/search/?api=1&query=Achariya+Arts+Science+College+Kanuvapet', TRUE);

-- Seeding Saradha Gangadharan College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000456', 'arts-cuddalore-saradha-gangadharan', 'Saradha Gangadharan College', 'Arts & Science', 'Mudaliarpet', 'Pondicherry', 'Lake Road, Mudaliarpet, Pondicherry 605004', NULL, 'N/A', 'Pondicherry University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000456', 11.9160, 79.8130, 'Pondicherry', 'https://www.google.com/maps/search/?api=1&query=Saradha+Gangadharan+College+Mudaliarpet', TRUE);

-- Seeding Raak Arts & Science College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000457', 'arts-cuddalore-raak', 'Raak Arts & Science College', 'Arts & Science', 'Villianur', 'Pondicherry', '9th Street, Perambai, Villianur, Pondicherry 605110', NULL, 'N/A', 'Pondicherry University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000457', 11.9120, 79.7560, 'Pondicherry', 'https://www.google.com/maps/search/?api=1&query=Raak+Arts+Science+College+Villianur', TRUE);

-- Seeding Dr. R K Shanmugam College Of Arts And Science
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000458', 'arts-kallakurichi-rks', 'Dr. R K Shanmugam College Of Arts And Science', 'Arts & Science', 'Kallakurichi', 'Kallakurichi', 'Po Box No 23, NH 68, Gandhi Road, Indili, Kallakurichi, Tamil Nadu 606202', NULL, 'N/A', 'Annamalai University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000458', 11.7384, 78.9614, 'Kallakurichi', 'https://www.google.com/maps/search/?api=1&query=Dr.+R+K+Shanmugam+College+Of+Arts+And+Science+Kallakurichi', TRUE);

-- Seeding Sri Vinayaga Arts And Science College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000459', 'arts-kallakurichi-vinayaga-ulundurpet', 'Sri Vinayaga Arts And Science College', 'Arts & Science', 'Ulundurpet', 'Kallakurichi', 'Ulundurpet, Kallakurichi, Tamil Nadu 606107', NULL, 'N/A', 'Thiruvalluvar University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000459', 11.6888, 79.2882, 'Kallakurichi', 'https://www.google.com/maps/search/?api=1&query=Sri+Vinayaga+Arts+And+Science+College+Ulundurpet', TRUE);

-- Seeding Bharathi Womens Arts and Science College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000460', 'arts-kallakurichi-bharathi-women', 'Bharathi Womens Arts and Science College', 'Arts & Science', 'Kallakurichi', 'Kallakurichi', 'Thatchur, Gandhi Road, Kallakurichi, Tamil Nadu 606202', NULL, 'N/A', 'Thiruvalluvar University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000460', 11.7420, 78.9690, 'Kallakurichi', 'https://www.google.com/maps/search/?api=1&query=Bharathi+Womens+Arts+and+Science+College+Kallakurichi', TRUE);

-- Seeding Sri Lakshmi College Of Arts & Science
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000461', 'arts-kallakurichi-lakshmi', 'Sri Lakshmi College Of Arts & Science', 'Arts & Science', 'Kallakurichi', 'Kallakurichi', 'Vrk Complex, Durugam Road, Gandhi Road, Kallakurichi, Tamil Nadu 606202', NULL, 'N/A', 'Thiruvalluvar University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000461', 11.7350, 78.9580, 'Kallakurichi', 'https://www.google.com/maps/search/?api=1&query=Sri+Lakshmi+College+Of+Arts+Science+Kallakurichi', TRUE);

-- Seeding Saratha Maha Vidyalaya Arts & Science College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000462', 'arts-kallakurichi-saratha-mahavidyalaya', 'Saratha Maha Vidyalaya Arts & Science College', 'Arts & Science', 'Ulundurpet', 'Kallakurichi', 'Pudu Edaikkal, Ulundurpet, Kallakurichi, Tamil Nadu 606107', NULL, 'N/A', 'Thiruvalluvar University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000462', 11.6888, 79.2882, 'Kallakurichi', 'https://www.google.com/maps/search/?api=1&query=Saratha+Maha+Vidyalaya+Arts+Science+College+Ulundurpet', TRUE);

-- Seeding Sri Vinayaga Arts and Science College (Sengurchi)
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000463', 'arts-kallakurichi-vinayaga-sengurchi', 'Sri Vinayaga Arts and Science College (Sengurchi)', 'Arts & Science', 'Ulundurpet', 'Kallakurichi', 'Sengurchi, Chennai-Trichy Highway, Ulundurpet, Kallakurichi, Tamil Nadu 606107', NULL, 'N/A', 'Thiruvalluvar University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000463', 11.6910, 79.2920, 'Kallakurichi', 'https://www.google.com/maps/search/?api=1&query=Sri+Vinayaga+Arts+and+Science+College+Sengurchi', TRUE);

-- Seeding Sri Laxmi Arts & Science College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000464', 'arts-kallakurichi-laxmi-pangaram', 'Sri Laxmi Arts & Science College', 'Arts & Science', 'Kallakurichi', 'Kallakurichi', 'Salem Main Road, Pangaram, Gandhi Road, Kallakurichi, Tamil Nadu 606202', NULL, 'N/A', 'Thiruvalluvar University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000464', 11.7310, 78.9500, 'Kallakurichi', 'https://www.google.com/maps/search/?api=1&query=Sri+Laxmi+Arts+Science+College+Pangaram', TRUE);

-- Seeding Arignar Anna Government Arts College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000465', 'arts-thiruvannamalai-arignar-anna-cheyyar', 'Arignar Anna Government Arts College', 'Arts & Science', 'Cheyyar', 'Tiruvannamalai', 'Tiruvettipuram Tindivanam Road, Cheyyar, Tiruvannamalai, Tamil Nadu 604407', NULL, 'N/A', 'Thiruvalluvar University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000465', 12.6596, 79.5414, 'Tiruvannamalai', 'https://www.google.com/maps/search/?api=1&query=Arignar+Anna+Government+Arts+College+Cheyyar', TRUE);

-- Seeding Shanmuga Industries Arts & Science College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000466', 'arts-thiruvannamalai-shanmuga-industries', 'Shanmuga Industries Arts & Science College', 'Arts & Science', 'Tiruvannamalai', 'Tiruvannamalai', 'Manalurpettai Main Road, Manalurpet, Tiruvannamalai, Tamil Nadu 606601', NULL, 'N/A', 'Thiruvalluvar University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000466', 12.2253, 79.0747, 'Tiruvannamalai', 'https://www.google.com/maps/search/?api=1&query=Shanmuga+Industries+Arts+Science+College+Tiruvannamalai', TRUE);

-- Seeding Thiruvannamalai Government Arts College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000467', 'arts-thiruvannamalai-govt-arts', 'Thiruvannamalai Government Arts College', 'Arts & Science', 'Tiruvannamalai', 'Tiruvannamalai', 'Chengam Road, National Highway 66, Thiruvannamalai, Tamil Nadu 606603', NULL, 'N/A', 'Thiruvalluvar University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000467', 12.2150, 79.0580, 'Tiruvannamalai', 'https://www.google.com/maps/search/?api=1&query=Thiruvannamalai+Government+Arts+College+Tiruvannamalai', TRUE);

-- Seeding Sri Akilandeswari Womens College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000468', 'arts-thiruvannamalai-akilandeswari-women', 'Sri Akilandeswari Womens College', 'Arts & Science', 'Vandavasi', 'Tiruvannamalai', 'Tindivanam Road, Vandavasi, Tiruvannamalai, Tamil Nadu 604408', NULL, 'N/A', 'Thiruvalluvar University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000468', 12.5039, 79.6105, 'Tiruvannamalai', 'https://www.google.com/maps/search/?api=1&query=Sri+Akilandeswari+Womens+College+Vandavasi', TRUE);

-- Seeding Indo American College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000469', 'arts-thiruvannamalai-indo-american', 'Indo American College', 'Arts & Science', 'Cheyyar', 'Tiruvannamalai', 'Perungalathur, Cheyyar, Tiruvannamalai, Tamil Nadu 604407', NULL, 'N/A', 'Thiruvalluvar University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000469', 12.6480, 79.5280, 'Tiruvannamalai', 'https://www.google.com/maps/search/?api=1&query=Indo+American+College+Cheyyar', TRUE);

-- Seeding Loyola College, Vettavalam
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000470', 'arts-thiruvannamalai-loyola-vettavalam', 'Loyola College, Vettavalam', 'Arts & Science', 'Vettavalam', 'Tiruvannamalai', 'Vettavalam, Olaipadi, Tiruvannamalai, Tamil Nadu 606754', NULL, 'N/A', 'Thiruvalluvar University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000470', 12.1103, 79.2558, 'Tiruvannamalai', 'https://www.google.com/maps/search/?api=1&query=Loyola+College+Vettavalam', TRUE);

-- Seeding Government Arts And Science College, Vandavasi
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000471', 'arts-thiruvannamalai-govt-vandavasi', 'Government Arts And Science College, Vandavasi', 'Arts & Science', 'Vandavasi', 'Tiruvannamalai', 'Vandavasi Main Road, Vandavasi, Tiruvannamalai, Tamil Nadu 604408', NULL, 'N/A', 'Thiruvalluvar University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000471', 12.5039, 79.6105, 'Tiruvannamalai', 'https://www.google.com/maps/search/?api=1&query=Government+Arts+And+Science+College+Vandavasi', TRUE);

-- Seeding Sun Arts and Science College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000472', 'arts-thiruvannamalai-sun', 'Sun Arts and Science College', 'Arts & Science', 'Tiruvannamalai', 'Tiruvannamalai', 'Keeranur Village, Konalur, Vettavalam Road, Tiruvannamalai, Tamil Nadu 606755', NULL, 'N/A', 'Thiruvalluvar University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000472', 12.1320, 79.2310, 'Tiruvannamalai', 'https://www.google.com/maps/search/?api=1&query=Sun+Arts+and+Science+College+Tiruvannamalai', TRUE);

-- Seeding King Nandivarman College Of Arts And Science
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000473', 'arts-thiruvannamalai-nandivarman', 'King Nandivarman College Of Arts And Science', 'Arts & Science', 'Vandavasi', 'Tiruvannamalai', 'Tindivanam Road, Vandavasi, Tiruvannamalai, Tamil Nadu 604408', NULL, 'N/A', 'Thiruvalluvar University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000473', 12.5039, 79.6105, 'Tiruvannamalai', 'https://www.google.com/maps/search/?api=1&query=King+Nandivarman+College+Of+Arts+And+Science+Vandavasi', TRUE);

-- Seeding Thiruvalluvar University Of Arts And Science College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000474', 'arts-tirupattur-thiruvalluvar-univ-arts', 'Thiruvalluvar University Of Arts And Science College', 'Arts & Science', 'Tirupattur', 'Tirupattur', 'Bargur Tirupattur Road, Gajalnaikenpatti, Tirupattur, Tamil Nadu 635901', NULL, 'N/A', 'Thiruvalluvar University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000474', 12.4820, 78.5320, 'Tirupattur', 'https://www.google.com/maps/search/?api=1&query=Thiruvalluvar+University+Of+Arts+And+Science+College+Tirupattur', TRUE);

-- Seeding Yelageri Arts & Science College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000475', 'arts-tirupattur-yelageri', 'Yelageri Arts & Science College', 'Arts & Science', 'Tirupattur', 'Tirupattur', 'Dharmapuri Tirupattur Road, Sevathur, Tirupattur, Tamil Nadu 635654', NULL, 'N/A', 'Thiruvalluvar University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000475', 12.4710, 78.6010, 'Tirupattur', 'https://www.google.com/maps/search/?api=1&query=Yelageri+Arts+Science+College+Tirupattur', TRUE);

-- Seeding Holy Cross Arts And Science College For Women
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000476', 'arts-tirupattur-holy-cross-women', 'Holy Cross Arts And Science College For Women', 'Arts & Science', 'Tirupattur', 'Tirupattur', 'Mollakarampatti Road, Periyakunichi, Tirupattur, Tamil Nadu 635602', NULL, 'N/A', 'Thiruvalluvar University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000476', 12.5120, 78.5810, 'Tirupattur', 'https://www.google.com/maps/search/?api=1&query=Holy+Cross+Arts+And+Science+College+For+Women+Tirupattur', TRUE);

-- Seeding Tirupattur Arts & Science College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000477', 'arts-tirupattur-arts-science', 'Tirupattur Arts & Science College', 'Arts & Science', 'Tirupattur', 'Tirupattur', 'Salai Nagar, Bosco Nagar, Tirupattur, Tamil Nadu 635601', NULL, 'N/A', 'Thiruvalluvar University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000477', 12.4932, 78.5680, 'Tirupattur', 'https://www.google.com/maps/search/?api=1&query=Tirupattur+Arts+Science+College+Tirupattur', TRUE);

-- Seeding Vanavil Arts and Science College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000478', 'arts-tirupattur-vanavil', 'Vanavil Arts and Science College', 'Arts & Science', 'Tirupattur', 'Tirupattur', 'Thayappa Gounder Street, Natrampalli, Jangalapuram, Tirupattur, Tamil Nadu 635852', NULL, 'N/A', 'Thiruvalluvar University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000478', 12.5645, 78.5292, 'Tirupattur', 'https://www.google.com/maps/search/?api=1&query=Vanavil+Arts+and+Science+College+Tirupattur', TRUE);

-- Seeding Sacred Heart College (Autonomous)
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000479', 'arts-tirupattur-sacred-heart', 'Sacred Heart College (Autonomous)', 'Arts & Science', 'Tirupattur', 'Tirupattur', 'Krishnagiri Road, Tirupattur, Tamil Nadu 635601', 1951, 'NAAC A+', 'Thiruvalluvar University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000479', 12.4912, 78.5620, 'Tirupattur', 'https://www.google.com/maps/search/?api=1&query=Sacred+Heart+College+Tirupattur', TRUE);

-- Seeding Don Bosco College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000480', 'arts-tirupattur-don-bosco', 'Don Bosco College', 'Arts & Science', 'Yelagiri Hills', 'Tirupattur', 'Athanavur, Yelagiri Hills, Tirupattur, Tamil Nadu 635853', NULL, 'N/A', 'Thiruvalluvar University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000480', 12.5780, 78.6380, 'Tirupattur', 'https://www.google.com/maps/search/?api=1&query=Don+Bosco+College+Yelagiri+Hills', TRUE);

-- Seeding SKS Womens Arts And Science College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000481', 'arts-tirupattur-sks-women', 'SKS Womens Arts And Science College', 'Arts & Science', 'Natrampalli', 'Tirupattur', 'T.V. Duraisamy Nagar, Thiriyalam, Natrampalli, Tirupattur, Tamil Nadu 635852', NULL, 'N/A', 'Thiruvalluvar University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000481', 12.5610, 78.5320, 'Tirupattur', 'https://www.google.com/maps/search/?api=1&query=SKS+Womens+Arts+And+Science+College+Natrampalli', TRUE);

-- Seeding Islamiah College (Autonomous)
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000482', 'arts-tirupattur-islamiah-auto', 'Islamiah College (Autonomous)', 'Arts & Science', 'Vaniyambadi', 'Tirupattur', 'Main Road, New Town, Vaniyambadi, Tamil Nadu 635751', 1919, 'N/A', 'Thiruvalluvar University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000482', 12.6841, 78.6251, 'Tirupattur', 'https://www.google.com/maps/search/?api=1&query=Islamiah+College+Vaniyambadi', TRUE);

-- Seeding Islamiah College For Men
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000483', 'arts-tirupattur-islamiah-men', 'Islamiah College For Men', 'Arts & Science', 'Vaniyambadi', 'Tirupattur', 'Alangayam Road, Vaniyambadi New Town, Vaniyambadi, Tamil Nadu 635751', NULL, 'N/A', 'Thiruvalluvar University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000483', 12.6841, 78.6251, 'Tirupattur', 'https://www.google.com/maps/search/?api=1&query=Islamiah+College+For+Men+Vaniyambadi', TRUE);

-- Seeding Islamiah Women''s Arts & Science College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000484', 'arts-tirupattur-islamiah-women', 'Islamiah Women''s Arts & Science College', 'Arts & Science', 'Vaniyambadi', 'Tirupattur', 'Near New Town, Vaniyambadi, Tirupattur District, Tamil Nadu 635751', NULL, 'N/A', 'Thiruvalluvar University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000484', 12.6841, 78.6251, 'Tirupattur', 'https://www.google.com/maps/search/?api=1&query=Islamiah+Womens+Arts+Science+College+Vaniyambadi', TRUE);

-- Seeding Marudhar Kesari Jain College for Women
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000485', 'arts-tirupattur-marudhar-kesari-women', 'Marudhar Kesari Jain College for Women', 'Arts & Science', 'Vaniyambadi', 'Tirupattur', 'Marudhar Nagar, Chinnallakuppam, Near C.K.Pudur, Vaniyambadi, Tamil Nadu 635751', 1994, 'N/A', 'Thiruvalluvar University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000485', 12.6710, 78.6420, 'Tirupattur', 'https://www.google.com/maps/search/?api=1&query=Marudhar+Kesari+Jain+College+for+Women+Vaniyambadi', TRUE);

-- Seeding Imayam Arts and Science College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000486', 'arts-tirupattur-imayam', 'Imayam Arts and Science College', 'Arts & Science', 'Vaniyambadi', 'Tirupattur', 'Vaniyambadi Rural Area, Vaniyambadi, Tamil Nadu 635751', NULL, 'N/A', 'Thiruvalluvar University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000486', 12.6841, 78.6251, 'Tirupattur', 'https://www.google.com/maps/search/?api=1&query=Imayam+Arts+and+Science+College+Vaniyambadi', TRUE);

-- Seeding Mazharul Uloom College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000487', 'arts-tirupattur-mazharul-uloom', 'Mazharul Uloom College', 'Arts & Science', 'Ambur', 'Tirupattur', 'Kasba, Ambur Town, Ambur, Tirupattur District, Tamil Nadu 635802', 1969, 'N/A', 'Thiruvalluvar University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000487', 12.7848, 78.7189, 'Tirupattur', 'https://www.google.com/maps/search/?api=1&query=Mazharul+Uloom+College+Ambur', TRUE);

-- Seeding Government Arts and Science College, Tirupattur
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000488', 'arts-tirupattur-govt-arts-science', 'Government Arts and Science College, Tirupattur', 'Arts & Science', 'Tirupattur', 'Tirupattur', 'Tirupattur Town, Tirupattur District, Tamil Nadu 635601', NULL, 'N/A', 'Thiruvalluvar University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000488', 12.4932, 78.5680, 'Tirupattur', 'https://www.google.com/maps/search/?api=1&query=Government+Arts+and+Science+College+Tirupattur', TRUE);

-- Seeding Satya Arts & Science College (Navalpur)
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000489', 'arts-ranipet-satya-navalpur', 'Satya Arts & Science College (Navalpur)', 'Arts & Science', 'Ranipet', 'Ranipet', 'Rasathupuram Navalpur, Ranipet, Tamil Nadu', NULL, 'N/A', 'Thiruvalluvar University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000489', 12.9274, 79.3327, 'Ranipet', 'https://www.google.com/maps/search/?api=1&query=Satya+Arts+Science+College+Keezhvisharam+Navalpur', TRUE);

-- Seeding Aringar Anna Government Women Arts College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000490', 'arts-ranipet-arignar-anna-govt-women', 'Aringar Anna Government Women Arts College', 'Arts & Science', 'Walajapet', 'Ranipet', 'MBT Road, Opposite Uma Elumalaiyan Kalyana Mandapam, Walajapet, Ranipet, Tamil Nadu', NULL, 'N/A', 'Thiruvalluvar University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000490', 12.9304, 79.3562, 'Ranipet', 'https://www.google.com/maps/search/?api=1&query=Aringar+Anna+Government+Women+Arts+College+Walajapet', TRUE);

-- Seeding SSS Colllege Of Arts Science & Management
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000491', 'arts-ranipet-sss', 'SSS Colllege Of Arts Science & Management', 'Arts & Science', 'Arcot', 'Ranipet', 'Bye Pass Road, Arcot, Ranipet, Tamil Nadu', NULL, 'N/A', 'Thiruvalluvar University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000491', 12.9056, 79.3331, 'Ranipet', 'https://www.google.com/maps/search/?api=1&query=SSS+Colllege+Of+Arts+Science+Management+Arcot', TRUE);

-- Seeding Global College Of Arts And Science College For Women
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000492', 'arts-ranipet-global-women', 'Global College Of Arts And Science College For Women', 'Arts & Science', 'Ranipet', 'Ranipet', 'Main Road, Near to Veppur, Muppathuvetti, Ranipet, Tamil Nadu', NULL, 'N/A', 'Thiruvalluvar University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000492', 12.9320, 79.3450, 'Ranipet', 'https://www.google.com/maps/search/?api=1&query=Global+College+Of+Arts+And+Science+College+For+Women+Ranipet', TRUE);

-- Seeding C Abdul Hakeem College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000493', 'arts-ranipet-c-abdul-hakeem', 'C Abdul Hakeem College', 'Arts & Science', 'Arcot', 'Ranipet', 'Mellvishram, Arcot, Ranipet, Tamil Nadu', NULL, 'N/A', 'Thiruvalluvar University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000493', 12.9056, 79.3331, 'Ranipet', 'https://www.google.com/maps/search/?api=1&query=C+Abdul+Hakeem+College+Arcot', TRUE);

-- Seeding Abdul Hakeem College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000494', 'arts-ranipet-abdul-hakeem-melvisharam', 'Abdul Hakeem College', 'Arts & Science', 'Melvisharam', 'Ranipet', 'National Highway, Hakeem Nagar, Melvisharam, Ranipet, Tamil Nadu 632509', NULL, 'N/A', 'Thiruvalluvar University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000494', 12.9404, 79.2558, 'Ranipet', 'https://www.google.com/maps/search/?api=1&query=Abdul+Hakeem+College+Melvisharam', TRUE);

-- Seeding MMES Womens Arts And Science College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000495', 'arts-ranipet-mmes-women', 'MMES Womens Arts And Science College', 'Arts & Science', 'Melvisharam', 'Ranipet', 'Melvisharam, Walaja Taluk, Ranipet, Tamil Nadu 632509', NULL, 'N/A', 'Thiruvalluvar University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000495', 12.9404, 79.2558, 'Ranipet', 'https://www.google.com/maps/search/?api=1&query=Mmes+Womens+Arts+And+Science+College+Melvisharam', TRUE);

-- Seeding Satya Arts & Science College (Melvisharam)
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000496', 'arts-ranipet-satya-melvisharam', 'Satya Arts & Science College (Melvisharam)', 'Arts & Science', 'Melvisharam', 'Ranipet', 'Duraisamy Street, Margabanthu Nagar, Rasathuvapuram, Kilvisharam, Melvisharam, Ranipet, Tamil Nadu', NULL, 'N/A', 'Thiruvalluvar University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000496', 12.9420, 79.2590, 'Ranipet', 'https://www.google.com/maps/search/?api=1&query=Sathya+Arts+Science+College+Melvisharam', TRUE);

-- Seeding Thiruvalluvar University
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000497', 'arts-vellore-thiruvalluvar-univ', 'Thiruvalluvar University', 'Arts & Science', 'Vellore', 'Vellore', 'Near Thiruvalam Bridge, Thiruvalluvar University, Vellore, Tamil Nadu 632115', NULL, 'N/A', 'Government of Tamil Nadu', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000497', 12.9860, 79.2120, 'Vellore', 'https://www.google.com/maps/search/?api=1&query=Thiruvalluvar+University+Vellore', TRUE);

-- Seeding Muthurangam Government Arts College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000498', 'arts-vellore-muthurangam', 'Muthurangam Government Arts College', 'Arts & Science', 'Vellore', 'Vellore', 'Otteri Road Bagayam, Vellore, Tamil Nadu 632002', NULL, 'N/A', 'Thiruvalluvar University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000498', 12.8980, 79.1310, 'Vellore', 'https://www.google.com/maps/search/?api=1&query=Muthurangam+Arts+College+Vellore', TRUE);

-- Seeding Voorhees College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000499', 'arts-vellore-voorhees', 'Voorhees College', 'Arts & Science', 'Vellore', 'Vellore', 'Anna Salai, Kosapet, Vellore, Tamil Nadu 632001', 1898, 'N/A', 'Thiruvalluvar University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000499', 12.9150, 79.1350, 'Vellore', 'https://www.google.com/maps/search/?api=1&query=Voorhees+College+Vellore', TRUE);

-- Seeding Auxilium College (Autonomous)
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000500', 'arts-vellore-auxilium', 'Auxilium College (Autonomous)', 'Arts & Science', 'Vellore', 'Vellore', '17th East Cross Road, Gandhi Nagar, Suthanthira Ponvizha Nagar, Vellore, Tamil Nadu 632006', 1954, 'N/A', 'Thiruvalluvar University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000500', 12.9580, 79.1475, 'Vellore', 'https://www.google.com/maps/search/?api=1&query=Auxilium+College+Vellore', TRUE);

-- Seeding Arcot Sri Mahakalakshmi Women''s College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000501', 'arts-vellore-arcot-mahakalakshmi-women', 'Arcot Sri Mahakalakshmi Women''s College', 'Arts & Science', 'Vellore', 'Vellore', 'Arcot - Arni Main Road, Vilapakkam, Vellore, Tamil Nadu 632521', NULL, 'N/A', 'Thiruvalluvar University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000501', 12.8250, 79.3120, 'Vellore', 'https://www.google.com/maps/search/?api=1&query=Arcot+Sri+Mahakalakshmi+Womens+College+Vellore', TRUE);

-- Seeding K M G College Of Arts & Science
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000502', 'arts-vellore-kmg', 'K M G College Of Arts & Science', 'Arts & Science', 'Gudiyattam', 'Vellore', 'Gudiyattam, Sethubandai, Vellore, Tamil Nadu 635803', NULL, 'N/A', 'Thiruvalluvar University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000502', 12.9450, 78.8820, 'Vellore', 'https://www.google.com/maps/search/?api=1&query=K+M+G+College+Of+Arts+Science+Vellore', TRUE);

-- Seeding Dlr College Of Arts And Science
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000503', 'arts-vellore-dlr', 'Dlr College Of Arts And Science', 'Arts & Science', 'Vellore', 'Vellore', 'Thathiravadi, Vilapakkam, Vellore, Tamil Nadu 632521', NULL, 'N/A', 'Thiruvalluvar University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000503', 12.8220, 79.3140, 'Vellore', 'https://www.google.com/maps/search/?api=1&query=Dlr+College+Of+Arts+And+Science+Vellore', TRUE);

-- Seeding Sree Abiraami Arts And Science College For Women
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000504', 'arts-vellore-abiraami-women', 'Sree Abiraami Arts And Science College For Women', 'Arts & Science', 'Vellore', 'Vellore', 'Katpadi Main Road, Kilalathur, Near Chennarayanapalli Keelalathur, Vellore, Tamil Nadu 632204', NULL, 'N/A', 'Thiruvalluvar University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000504', 12.9910, 79.0820, 'Vellore', 'https://www.google.com/maps/search/?api=1&query=Sree+Abiraami+Arts+And+Science+College+For+Women+Vellore', TRUE);

-- Seeding Apollo Arts & Science College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000505', 'arts-tiruvallur-apollo', 'Apollo Arts & Science College', 'Arts & Science', 'Tiruvallur', 'Tiruvallur', 'Padur, Puduvallur, Tiruvallur, Tamil Nadu', NULL, 'N/A', 'University of Madras', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000505', 13.1250, 79.8820, 'Tiruvallur', 'https://www.google.com/maps/search/?api=1&query=Apollo+Arts+Science+College+Tiruvallur', TRUE);

-- Seeding Thirumurugan College Of Arts And Science For Women
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000506', 'arts-tiruvallur-thirumurugan-women', 'Thirumurugan College Of Arts And Science For Women', 'Arts & Science', 'Tiruvallur', 'Tiruvallur', 'Kolundalur Road, Kosavanpalayam, Tirupasur, Tiruvallur, Tamil Nadu 631203', NULL, 'N/A', 'University of Madras', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000506', 13.1480, 79.8920, 'Tiruvallur', 'https://www.google.com/maps/search/?api=1&query=Thirumurugan+College+Of+Arts+And+Science+For+Women+Tiruvallur', TRUE);

-- Seeding Ponnusamy Nadar Arts And Science College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000507', 'arts-tiruvallur-ponnusamy-nadar', 'Ponnusamy Nadar Arts And Science College', 'Arts & Science', 'Tiruvallur', 'Tiruvallur', 'Cth Road, Thozhur, Tiruvallur, Tamil Nadu 602025', NULL, 'N/A', 'University of Madras', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000507', 13.1110, 79.9480, 'Tiruvallur', 'https://www.google.com/maps/search/?api=1&query=Ponnusamy+Nadar+Arts+And+Science+College+Tiruvallur', TRUE);

-- Seeding John Bosco Arts & Science College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000508', 'arts-tiruvallur-john-bosco', 'John Bosco Arts & Science College', 'Arts & Science', 'Tiruvallur', 'Tiruvallur', 'Tiruvallur High Road, Kakkalur, Tiruvallur, Tamil Nadu 602003', NULL, 'N/A', 'University of Madras', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000508', 13.1280, 79.9240, 'Tiruvallur', 'https://www.google.com/maps/search/?api=1&query=John+Bosco+Arts+Science+College+Tiruvallur', TRUE);

-- Seeding Essm College Of Arts and Science
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000509', 'arts-tiruvallur-essm', 'Essm College Of Arts and Science', 'Arts & Science', 'Podaturpet', 'Tiruvallur', 'Podaturpet, Podaturpeta, Tiruvallur, Tamil Nadu 631208', NULL, 'N/A', 'University of Madras', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000509', 13.2982, 79.6865, 'Tiruvallur', 'https://www.google.com/maps/search/?api=1&query=Essm+College+Of+Arts+and+Science+Podaturpet', TRUE);

-- Seeding Vishwaksena Arts & Science College For Women
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000510', 'arts-tiruvallur-vishwaksena-women', 'Vishwaksena Arts & Science College For Women', 'Arts & Science', 'Tiruvallur', 'Tiruvallur', 'Sriperumbudur - Thiruvallur Highway, Polivakkam, Tiruvallur, Tamil Nadu 602002', NULL, 'N/A', 'University of Madras', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000510', 13.0680, 79.9120, 'Tiruvallur', 'https://www.google.com/maps/search/?api=1&query=Vishwaksena+Arts+Science+College+For+Women+Tiruvallur', TRUE);

-- Seeding Sriram College Of Arts & Science
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000511', 'arts-tiruvallur-sriram', 'Sriram College Of Arts & Science', 'Arts & Science', 'Tiruvallur', 'Tiruvallur', 'Perumalpattu, Veppampattu, Kakkalur, Tiruvallur, Tamil Nadu 602024', NULL, 'N/A', 'University of Madras', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000511', 13.1280, 79.9240, 'Tiruvallur', 'https://www.google.com/maps/search/?api=1&query=Sriram+College+Of+Arts+Science+Tiruvallur', TRUE);

-- Seeding Vivekananda Vision Arts & Science College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000512', 'arts-tiruvallur-vivekananda-vision', 'Vivekananda Vision Arts & Science College', 'Arts & Science', 'Tiruvallur', 'Tiruvallur', 'Katchur, Tiruvallur, Tamil Nadu 602025', NULL, 'N/A', 'University of Madras', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000512', 13.2420, 79.9280, 'Tiruvallur', 'https://www.google.com/maps/search/?api=1&query=Vivekananda+Vision+Arts+Science+College+Katchur', TRUE);

-- Seeding Akshaya College Of Arts and Science
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000513', 'arts-kanchipuram-akshaya', 'Akshaya College Of Arts and Science', 'Arts & Science', 'Kanchipuram', 'Kanchipuram', 'Nelli, Kanchipuram, Tamil Nadu 631561', NULL, 'N/A', 'University of Madras', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000513', 12.7880, 79.7280, 'Kanchipuram', 'https://www.google.com/maps/search/?api=1&query=Akshaya+College+Of+Arts+and+Science+Kanchipuram', TRUE);

-- Seeding Pachaiyappan Mens Arts College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000514', 'arts-kanchipuram-pachaiyappan-men', 'Pachaiyappan Mens Arts College', 'Arts & Science', 'Kanchipuram', 'Kanchipuram', 'Chengalpet Road, Thrivulluvar Nagar, Kanchipuram, Tamil Nadu 631501', NULL, 'N/A', 'University of Madras', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000514', 12.8280, 79.7120, 'Kanchipuram', 'https://www.google.com/maps/search/?api=1&query=Pachaiyappan+Mens+Arts+College+Kanchipuram', TRUE);

-- Seeding Pachaiyappan Womens Arts College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000515', 'arts-kanchipuram-pachaiyappan-women', 'Pachaiyappan Womens Arts College', 'Arts & Science', 'Kanchipuram', 'Kanchipuram', 'Vegavathi Nathi Road, Chinna Kanchipuram, Near Rangasamy Kulam, Kanchipuram, Tamil Nadu 631501', NULL, 'N/A', 'University of Madras', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000515', 12.8350, 79.7180, 'Kanchipuram', 'https://www.google.com/maps/search/?api=1&query=Pachaiyappan+Womens+Arts+College+Kanchipuram', TRUE);

-- Seeding Kanchi Shri Krishna College Of Arts And Science
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000516', 'arts-kanchipuram-kanchi-krishna', 'Kanchi Shri Krishna College Of Arts And Science', 'Arts & Science', 'Kanchipuram', 'Kanchipuram', 'Kilambi, Krishnapuram, Kilambi, Kanchipuram, Tamil Nadu 631551', NULL, 'N/A', 'University of Madras', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000516', 12.8420, 79.6640, 'Kanchipuram', 'https://www.google.com/maps/search/?api=1&query=Kanchi+Shri+Krishna+College+Of+Arts+And+Science+Kanchipuram', TRUE);

-- Seeding Christ Arts and Science College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000517', 'arts-kanchipuram-christ', 'Christ Arts and Science College', 'Arts & Science', 'Kanchipuram', 'Kanchipuram', 'Thiruvallur Taluk and District, Kilacheri, Mappedu Junction, Kanchipuram, Tamil Nadu 631402', NULL, 'N/A', 'University of Madras', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000517', 13.0120, 79.9050, 'Kanchipuram', 'https://www.google.com/maps/search/?api=1&query=Christ+Arts+and+Science+College+Kanchipuram', TRUE);

-- Seeding Sri Malolan College Arts & Science
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000518', 'arts-kanchipuram-malolan', 'Sri Malolan College Arts & Science', 'Arts & Science', 'Madurantakam', 'Kanchipuram', 'N H 45 Mocheri Road, Madurantakam, Kanchipuram, Tamil Nadu 603306', NULL, 'N/A', 'University of Madras', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000518', 12.5097, 79.8845, 'Kanchipuram', 'https://www.google.com/maps/search/?api=1&query=Sri+Malolan+College+Arts+Science+Madurantakam', TRUE);

-- Seeding Meenakshi Ammal Arts And Science College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000519', 'arts-kanchipuram-meenakshi-ammal', 'Meenakshi Ammal Arts And Science College', 'Arts & Science', 'Uttiramerur', 'Kanchipuram', 'Uttiramerur, Kanchipuram, Tamil Nadu 603406', NULL, 'N/A', 'University of Madras', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000519', 12.6180, 79.7080, 'Kanchipuram', 'https://www.google.com/maps/search/?api=1&query=Meenakshi+Ammal+Arts+And+Science+College+Uttiramerur', TRUE);

-- Seeding Apollo Arts & Science College (Sriperumbudur)
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000520', 'arts-kanchipuram-apollo-sriperumbudur', 'Apollo Arts & Science College (Sriperumbudur)', 'Arts & Science', 'Sriperumbudur', 'Kanchipuram', 'Mevaloorkuppam, Valarpuram Post, Sriperumbudur, Kanchipuram, Tamil Nadu 602105', NULL, 'N/A', 'University of Madras', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000520', 12.9734, 79.9525, 'Kanchipuram', 'https://www.google.com/maps/search/?api=1&query=Apollo+Arts+science+College+Sriperumbudur', TRUE);

-- Seeding SRM Arts And Science College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000521', 'arts-chengalpattu-srm', 'SRM Arts And Science College', 'Arts & Science', 'Kattankolathur', 'Chengalpattu', 'GST Road, Srm Nagar, Kattankolathur, Chengalpattu, Tamil Nadu 603203', 1993, 'N/A', 'University of Madras', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000521', 12.8223, 80.0381, 'Chengalpattu', 'https://www.google.com/maps/search/?api=1&query=SRM+Arts+And+Science+College+Kattankolathur', TRUE);

-- Seeding Rajeswari Vedachalam Government Arts College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000522', 'arts-chengalpattu-rajeswari-vedachalam', 'Rajeswari Vedachalam Government Arts College', 'Arts & Science', 'Chengalpattu', 'Chengalpattu', 'GST Road, Anna Nagar, Chengalpattu, Tamil Nadu 603001', 1970, 'N/A', 'University of Madras', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000522', 12.6950, 79.9820, 'Chengalpattu', 'https://www.google.com/maps/search/?api=1&query=Rajeswari+Vedachalam+Government+Arts+College+Chengalpattu', TRUE);

-- Seeding Guru Shree Shantivijai Jain Arts and Science College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000523', 'arts-chengalpattu-jain', 'Guru Shree Shantivijai Jain Arts and Science College', 'Arts & Science', 'Kalpakkam', 'Chengalpattu', 'Nallur Village, Ecr Manamal Post, Thirukazhukundram Taluk, Kalpakkam, Chengalpattu, Tamil Nadu 603102', NULL, 'N/A', 'University of Madras', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000523', 12.5039, 80.1558, 'Chengalpattu', 'https://www.google.com/maps/search/?api=1&query=Guru+Shree+Shantivijai+Jain+Arts+and+Science+College+Kalpakkam', TRUE);

-- Seeding Annai Theresa Arts & Science College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000524', 'arts-chengalpattu-annai-theresa', 'Annai Theresa Arts & Science College', 'Arts & Science', 'Chengalpattu', 'Chengalpattu', 'Alagesan Nagar, Chengalpattu, Tamil Nadu 603001', NULL, 'N/A', 'University of Madras', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000524', 12.6850, 79.9650, 'Chengalpattu', 'https://www.google.com/maps/search/?api=1&query=Annai+Theresa+Arts+Science+College+Chengalpattu', TRUE);

-- Seeding Hindustan College Of Arts & Science
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000525', 'arts-chennai-hindustan', 'Hindustan College Of Arts & Science', 'Arts & Science', 'Chennai', 'Chennai', 'Rajiv Gandhi Salai, Padur, Chennai, Tamil Nadu 603103', 1995, 'N/A', 'University of Madras', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000525', 12.7936, 80.2185, 'Chennai', 'https://www.google.com/maps/search/?api=1&query=Hindustan+College+Of+Arts+Science+Padur', TRUE);

-- Seeding Annai Violet Arts & Science College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000526', 'arts-chennai-violet', 'Annai Violet Arts & Science College', 'Arts & Science', 'Chennai', 'Chennai', 'Violet College Road, Meenambedu, Ambattur, Chennai, Tamil Nadu 600053', 1997, 'N/A', 'University of Madras', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000526', 13.1143, 80.1548, 'Chennai', 'https://www.google.com/maps/search/?api=1&query=Annai+Violet+Arts+Science+College+Ambattur', TRUE);

-- Seeding Madras University (Chepauk Campus)
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000527', 'arts-chennai-madras-university', 'Madras University (Chepauk Campus)', 'Arts & Science', 'Chennai', 'Chennai', 'Kamarajar Road, Chepauk, Opposite Anna Square, Navalar Nagar, Chepauk, Chennai, Tamil Nadu 600005', 1857, 'N/A', 'Government of Tamil Nadu', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000527', 13.0645, 80.2818, 'Chennai', 'https://www.google.com/maps/search/?api=1&query=Madras+University+Chepauk+Chennai', TRUE);

-- Seeding Loyola College (Autonomous)
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000528', 'arts-chennai-loyola', 'Loyola College (Autonomous)', 'Arts & Science', 'Chennai', 'Chennai', 'Sterling Road, Nungambakkam, Near Nungambakkam Railway Station, Chennai, Tamil Nadu 600034', 1925, 'NAAC A++', 'University of Madras', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000528', 13.0601, 80.2407, 'Chennai', 'https://www.google.com/maps/search/?api=1&query=Loyola+College+Nungambakkam+Chennai', TRUE);

-- Seeding Jayam Arts and Science College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000529', 'arts-dharmapuri-jayam', 'Jayam Arts and Science College', 'Arts & Science', 'Konangihalli', 'Dharmapuri', '489-A Konangihalli, Dharmapuri, Tamil Nadu', NULL, 'N/A', 'Periyar University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000529', 12.2178, 78.0712, 'Dharmapuri', 'https://www.google.com/maps/search/?api=1&query=Jayam+Arts+and+Science+College+Konangihalli', TRUE);

-- Seeding Sakthikailash Womens College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000530', 'arts-dharmapuri-sakthikailash-women', 'Sakthikailash Womens College', 'Arts & Science', 'Matlamapatti', 'Dharmapuri', 'Dharmapuri Krishnagiri NH Road, Matlamapatti, Dharmapuri, Tamil Nadu', NULL, 'N/A', 'Periyar University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000530', 12.3025, 78.1154, 'Dharmapuri', 'https://www.google.com/maps/search/?api=1&query=Sakthikailash+Womens+College+Matlamapatti', TRUE);

-- Seeding Government Arts College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000531', 'arts-dharmapuri-govt-arts', 'Government Arts College', 'Arts & Science', 'Dharmapuri', 'Dharmapuri', 'Salem Main Road, Dharmapuri, Tamil Nadu 636705', NULL, 'N/A', 'Periyar University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000531', 12.1150, 78.1480, 'Dharmapuri', 'https://www.google.com/maps/search/?api=1&query=Government+Arts+College+Dharmapuri', TRUE);

-- Seeding Sri Vijay Vidyalaya College Of Arts And Science
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000532', 'arts-dharmapuri-sri-vijay-vidyalaya', 'Sri Vijay Vidyalaya College Of Arts And Science', 'Arts & Science', 'Nallampalli', 'Dharmapuri', 'Nallampalli, Dharmapuri, Tamil Nadu', NULL, 'N/A', 'Periyar University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000532', 12.0620, 78.1130, 'Dharmapuri', 'https://www.google.com/maps/search/?api=1&query=Sri+Vijay+Vidyalaya+College+Of+Arts+And+Science+Nallampalli', TRUE);

-- Seeding Sri Vidya Mandir Arts & Science College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000533', 'arts-dharmapuri-sri-vidya-mandir', 'Sri Vidya Mandir Arts & Science College', 'Arts & Science', 'Katteri', 'Dharmapuri', 'Katteri, Dharmapuri, Tamil Nadu', NULL, 'N/A', 'Periyar University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000533', 12.2450, 78.2980, 'Dharmapuri', 'https://www.google.com/maps/search/?api=1&query=Sri+Vidya+Mandir+Arts+Science+College+Katteri', TRUE);

-- Seeding Sri Moogambigai College Of Arts And Science For Women
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000534', 'arts-dharmapuri-moogambigai-women', 'Sri Moogambigai College Of Arts And Science For Women', 'Arts & Science', 'Themmarayanahalli', 'Dharmapuri', 'Themmarayanahalli, Dharmapuri, Tamil Nadu', NULL, 'N/A', 'Periyar University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000534', 12.2220, 78.1120, 'Dharmapuri', 'https://www.google.com/maps/search/?api=1&query=Sri+Moogambigai+College+Of+Arts+And+Science+For+Women+Themmarayanahalli', TRUE);

-- Seeding Pachamuthu Arts And Science Women's College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000535', 'arts-dharmapuri-pachamuthu-women', 'Pachamuthu Arts And Science Women''s College', 'Arts & Science', 'Dharmapuri Bazaar', 'Dharmapuri', 'Salem Main Road, Dharmapuri Bazaar, Dharmapuri, Tamil Nadu', NULL, 'N/A', 'Periyar University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000535', 12.1280, 78.1560, 'Dharmapuri', 'https://www.google.com/maps/search/?api=1&query=Pachamuthu+Arts+And+Science+Womens+College+Dharmapuri', TRUE);

-- Seeding Don Bosco College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000536', 'arts-dharmapuri-don-bosco', 'Don Bosco College', 'Arts & Science', 'Thokkampatti', 'Dharmapuri', 'Avvaiyar Street, Thokkampatti, Dharmapuri, Tamil Nadu', NULL, 'N/A', 'Periyar University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000536', 12.1480, 78.1280, 'Dharmapuri', 'https://www.google.com/maps/search/?api=1&query=Don+Bosco+College+Thokkampatti', TRUE);

-- Seeding ERK Arts & Science College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000537', 'arts-dharmapuri-erk', 'ERK Arts & Science College', 'Arts & Science', 'Pappireddipatti', 'Dharmapuri', 'Harur Salem Main Road, Pappireddipatti, Dharmapuri, Tamil Nadu', NULL, 'N/A', 'Periyar University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000537', 11.9160, 78.3680, 'Dharmapuri', 'https://www.google.com/maps/search/?api=1&query=ERK+Arts+Science+College+Pappireddipatti', TRUE);

-- Seeding Marutam Nelli's Jayam Arts & Science College
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000538', 'arts-dharmapuri-marutam-nellis-jayam', 'Marutam Nelli''s Jayam Arts & Science College', 'Arts & Science', 'Somenahalli', 'Dharmapuri', 'Pennagaram Main Road, Somenahalli, Dharmapuri, Tamil Nadu', NULL, 'N/A', 'Periyar University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000538', 12.1250, 77.9820, 'Dharmapuri', 'https://www.google.com/maps/search/?api=1&query=Marutam+Nellis+Jayam+Arts+Science+College+Somenahalli', TRUE);

-- Seeding Periyar University College of Arts and Science (Harur)
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000539', 'arts-dharmapuri-periyar-univ-harur', 'Periyar University College of Arts and Science (Harur)', 'Arts & Science', 'Harur', 'Dharmapuri', 'Harur, Dharmapuri, Tamil Nadu 636903', NULL, 'N/A', 'Periyar University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000539', 12.0620, 78.4890, 'Dharmapuri', 'https://www.google.com/maps/search/?api=1&query=Periyar+University+College+of+Arts+and+Science+Harur', TRUE);

-- Seeding Periyar University College of Arts and Science (Pappireddipatti)
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000540', 'arts-dharmapuri-periyar-univ-pappireddipatti', 'Periyar University College of Arts and Science (Pappireddipatti)', 'Arts & Science', 'Pappireddipatti', 'Dharmapuri', 'Pappireddipatti, Dharmapuri, Tamil Nadu 636905', NULL, 'N/A', 'Periyar University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000540', 11.9120, 78.3620, 'Dharmapuri', 'https://www.google.com/maps/search/?api=1&query=Periyar+University+College+of+Arts+and+Science+Pappireddipatti', TRUE);

-- Seeding Periyar University Constituent College of Arts and Science (Pennagaram)
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000541', 'arts-dharmapuri-periyar-univ-pennagaram', 'Periyar University Constituent College of Arts and Science (Pennagaram)', 'Arts & Science', 'Pennagaram', 'Dharmapuri', 'Pennagaram, Dharmapuri, Tamil Nadu 636803', NULL, 'N/A', 'Periyar University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000541', 12.1290, 77.8920, 'Dharmapuri', 'https://www.google.com/maps/search/?api=1&query=Periyar+University+Constituent+College+of+Arts+and+Science+Pennagaram', TRUE);

-- Seeding Govt. Arts and Science College for Women (Karimangalam)
INSERT INTO colleges (id, college_code, college_name, college_type, city, district, address, established_year, accreditation, affiliation, website_url, is_active)
VALUES ('00000000-0000-0000-0000-000000000542', 'arts-dharmapuri-govt-women-karimangalam', 'Govt. Arts and Science College for Women (Karimangalam)', 'Arts & Science', 'Karimangalam', 'Dharmapuri', 'Karimangalam, Dharmapuri, Tamil Nadu 635111', NULL, 'N/A', 'Periyar University', NULL, TRUE);
INSERT INTO college_locations (college_id, latitude, longitude, landmark, map_url, verified)
VALUES ('00000000-0000-0000-0000-000000000542', 12.3025, 78.1154, 'Dharmapuri', 'https://www.google.com/maps/search/?api=1&query=Govt+Arts+and+Science+College+for+Women+Karimangalam', TRUE);


-- DEVELOPER PROFILE SCHEMA
-- ==========================================
CREATE TABLE IF NOT EXISTS developer_profiles (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name VARCHAR(200) NOT NULL DEFAULT 'Developer Name',
    bio TEXT,
    photo_url TEXT,
    whatsapp_number VARCHAR(20),
    github_url VARCHAR(200),
    linkedin_url VARCHAR(200),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Seed initial blank developer profile
INSERT INTO developer_profiles (id, name, bio)
VALUES ('00000000-0000-0000-0000-000000000001', 'Bala Subbramanian', 'Passionate developer and creator of Thedal.')
ON CONFLICT (id) DO NOTHING;

-- Enable RLS for developer_profiles
ALTER TABLE developer_profiles ENABLE ROW LEVEL SECURITY;

-- Allow public read access to developer profile
DROP POLICY IF EXISTS "Public profiles are viewable by everyone" ON developer_profiles;
CREATE POLICY "Public profiles are viewable by everyone" ON developer_profiles
    FOR SELECT USING (true);

-- Allow admins to update the developer profile
DROP POLICY IF EXISTS "Admins can update developer profiles" ON developer_profiles;
CREATE POLICY "Admins can update developer profiles" ON developer_profiles
    FOR ALL USING (
        EXISTS (
            SELECT 1 FROM admin_profiles WHERE user_id = auth.uid()
        )
    );
