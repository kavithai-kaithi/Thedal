# AI College Finder – Monitoring & Alerts

## 1. Purpose
Monitoring continuously checks whether the application is healthy.

## 2. Monitor

### Application
- Availability
- Response time
- Error rate

### Backend
- CPU
- Memory
- Request count

### Database
- Connection status
- Query performance
- Storage

## 3. Health Endpoint
Example:
```text
GET /health
```

Response:
```json
{"status":"healthy"}
```

## 4. Alerts
Useful alerts include:
- Application down
- High error rate
- Database unavailable
- Slow API responses
- Storage near limit

## 5. Verification
- [ ] Health check exists
- [ ] Application monitored
- [ ] Database monitored
- [ ] Errors monitored
- [ ] Alerts configured
