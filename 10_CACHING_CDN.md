# AI College Finder – Caching & CDN

## 1. Purpose
Caching reduces repeated work and can improve response speed.

## 2. Suitable Cached Data
Examples:
- Popular colleges
- District lists
- Course lists
- Frequently requested public college information

Avoid incorrectly caching private user data.

## 3. CDN
Use a CDN for static assets such as:
- Images
- CSS
- JavaScript
- Fonts

## 4. Search Optimization
```text
Search Request
 ↓
Cache if suitable
 ↓
Database/Search
 ↓
Result
```

## 5. Verification
- [ ] Static assets optimized
- [ ] Images optimized
- [ ] Cache strategy documented
- [ ] CDN configured if needed
- [ ] Cached data stays correct
- [ ] Private data is protected
