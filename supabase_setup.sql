-- AI College Finder - Supabase Database Setup & Seeding

-- 1. Enable extensions
CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- 2. Create tables
CREATE TABLE IF NOT EXISTS colleges (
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
ALTER TABLE colleges ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Anyone can view colleges" ON colleges FOR SELECT USING (is_active = TRUE);

ALTER TABLE college_locations ENABLE ROW LEVEL SECURITY;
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
CREATE POLICY "Public profiles are viewable by everyone" ON developer_profiles
    FOR SELECT USING (true);

-- Allow admins to update the developer profile
CREATE POLICY "Admins can update developer profiles" ON developer_profiles
    FOR ALL USING (
        EXISTS (
            SELECT 1 FROM admin_profiles WHERE user_id = auth.uid()
        )
    );
