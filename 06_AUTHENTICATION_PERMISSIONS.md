# AI College Finder – Authentication & Permissions

## 1. Authentication
Authentication verifies the identity of a user.

```text
Email + Password
  ↓
Authentication Service
  ↓
Verified User
  ↓
Dashboard
```

## 2. Roles

### Student
- Login
- Search colleges
- View colleges
- Manage own profile
- Save colleges

### Admin
- Login
- Manage colleges
- Manage users
- Manage locations
- Access admin dashboard

## 3. Authorization
Authentication asks who the user is. Authorization determines what the user can do.

Example:
```text
Student → Cannot delete colleges
Admin   → Can delete colleges
```

## 4. Protected Routes
Examples:
```text
/student/profile
/student/saved
/admin
/admin/colleges
/admin/users
```

## 5. Testing
- [ ] Valid signup
- [ ] Invalid signup
- [ ] Valid login
- [ ] Wrong password
- [ ] Logout
- [ ] Protected routes
- [ ] Student access rules
- [ ] Admin access rules
- [ ] Unauthorized admin access blocked
