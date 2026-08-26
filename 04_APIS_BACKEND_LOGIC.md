# AI College Finder – APIs & Backend Logic

## 1. Purpose
The backend processes frontend requests, applies business rules, and communicates with databases and external services.

## 2. Example API Groups

### Authentication
```text
POST /api/auth/register
POST /api/auth/login
POST /api/auth/logout
POST /api/auth/reset-password
```

### Colleges
```text
GET /api/colleges
GET /api/colleges/:id
POST /api/colleges
PUT /api/colleges/:id
DELETE /api/colleges/:id
```

### Profile
```text
GET /api/profile
PUT /api/profile
```

### Search
```text
GET /api/search?q=engineering
```

### AI Search
```text
POST /api/ai/search
```

## 3. Request Flow
```text
Frontend
  ↓
API
  ↓
Validation
  ↓
Authentication/Authorization
  ↓
Business Logic
  ↓
Database
  ↓
Response
```

## 4. Backend Responsibilities
- Authentication
- Authorization
- Validation
- CRUD
- Search/filtering
- AI integration
- Error handling
- Logging

## 5. CRUD
Create: POST /api/colleges
Read: GET /api/colleges
Update: PUT /api/colleges/:id
Delete: DELETE /api/colleges/:id

## 6. Response Format
```json
{"success":true,"data":[],"message":"Colleges retrieved successfully"}
```

## 7. Error Format
```json
{"success":false,"message":"College not found"}
```

## 8. Verification
- [ ] Endpoints exist
- [ ] Validation exists
- [ ] Auth checks exist
- [ ] Admin authorization exists
- [ ] Database connected
- [ ] Errors handled
- [ ] APIs tested
