# AI College Finder – Security

## 1. Security Goals
Protect:
- Student accounts
- Personal information
- Admin accounts
- Database
- API keys
- Admin operations

## 2. Authentication Security
Use secure authentication, session/token protection, password reset security, and HTTPS.

## 3. Authorization
Admin operations must verify the user's role.

```text
Request
 ↓
Authenticated?
 ↓
Admin?
 ↓
Allow operation
```

## 4. Input Validation
Validate:
- Email
- Password
- Search values
- College names
- Phone numbers
- URLs
- Coordinates

## 5. API Security
Use:
- Authentication
- Authorization
- Validation
- Rate limiting where appropriate
- HTTPS

## 6. Secret Management
Never commit:
```text
.env
passwords
private credentials
API secrets
```

## 7. Security Testing
- [ ] HTTPS
- [ ] Authentication protection
- [ ] Admin authorization
- [ ] Input validation
- [ ] API protection
- [ ] Secrets protected
- [ ] Database security
