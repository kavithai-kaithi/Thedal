# AI College Finder – Database & Storage

## 1. Recommended Database
PostgreSQL is recommended, with Supabase providing hosted PostgreSQL and related services.

## 2. Main Tables

### profiles
```text
id
user_id
full_name
phone
district
created_at
updated_at
```

### colleges
```text
id
college_name
district
address
pincode
description
website
phone
latitude
longitude
created_at
updated_at
```

### courses
```text
id
college_id
course_name
department
duration
```

### favorites
```text
id
user_id
college_id
created_at
```

## 3. Relationships
```text
User → Profile
College → Courses
User → Favorites → College
```

## 4. Location Data
Store:
- Address
- District
- Pincode
- Latitude
- Longitude
- Google Maps URL
- Place ID if available

## 5. Security
Use:
- Authentication
- Authorization
- Row Level Security where supported
- Validation
- Restricted database access

## 6. Backup
Maintain a recovery strategy for important database data.

## 7. Verification
- [ ] Database exists
- [ ] Tables exist
- [ ] Relationships work
- [ ] College data stored
- [ ] Student profile stored
- [ ] Location data stored
- [ ] Admin operations work
- [ ] Security policies configured
