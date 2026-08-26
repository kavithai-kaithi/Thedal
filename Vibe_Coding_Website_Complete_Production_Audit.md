# VIBE CODING WEBSITE --- COMPLETE PRODUCTION AUDIT & PROOF CHECKLIST

## Purpose

Use this document to audit an **already-created AI/vibe-coded website**.

The goal is **NOT to rebuild the website**.

The goal is to inspect the existing project and prove:

1.  Which production engineering components already exist.
2.  Where each component is implemented.
3.  How each component is used.
4.  What evidence proves that it works.
5.  What is missing, incomplete, mocked, hard-coded, or unsafe.
6.  What should be fixed, if anything.

------------------------------------------------------------------------

# 1. AUDIT RULES

The AI performing this audit MUST follow these rules:

-   Do not assume a feature exists just because a file or dependency
    exists.
-   Do not mark something as complete only because the UI displays it.
-   Inspect the actual source code, configuration, database, API routes,
    deployment configuration, and tests.
-   Run the project where possible.
-   Test important user flows.
-   Trace important features from UI → frontend logic → API/backend →
    database/external service.
-   Distinguish between:
    -   `VERIFIED`
    -   `PARTIALLY VERIFIED`
    -   `PRESENT BUT NOT VERIFIED`
    -   `MISSING`
    -   `NOT APPLICABLE`
-   Never invent evidence.
-   Every `VERIFIED` item must have concrete proof.
-   Give exact file paths, component names, function names, API routes,
    database tables, environment variables, configuration files, or test
    results whenever available.
-   If something is handled by a third-party platform, identify the
    platform and explain what is controlled by the project and what is
    controlled by the platform.
-   Do not modify the project during the audit unless explicitly
    instructed to fix something.

------------------------------------------------------------------------

# 2. FIRST: UNDERSTAND THE PROJECT

Before checking individual categories, identify:

### Project information

-   Project name:
-   Project type:
-   Framework:
-   Programming language:
-   Package manager:
-   Build tool:
-   Frontend framework:
-   Backend framework:
-   Database:
-   Authentication provider:
-   External APIs:
-   AI services:
-   Hosting provider:
-   Repository/version control:
-   Testing framework:
-   Monitoring/error tracking tools:
-   CDN/caching provider:

### Files to inspect first

Look for:

-   `package.json`
-   `README.md`
-   `.env.example`
-   environment configuration
-   source folders
-   API/backend folders
-   database/migration folders
-   authentication configuration
-   deployment configuration
-   Docker files
-   CI/CD files
-   test folders
-   configuration files
-   routing configuration
-   middleware
-   server functions
-   edge functions
-   cloud functions
-   schema files

Do not stop after reading `package.json`.

------------------------------------------------------------------------

# 3. MASTER PRODUCTION STACK AUDIT

Create this table in the final audit report.

  \#   Area                           Status   Exact Location   How It Is Used   Proof
  ---- ------------------------------ -------- ---------------- ---------------- -------
  1    System Design                                                             
  2    System Architecture                                                       
  3    Frontend                                                                  
  4    APIs & Backend Logic                                                      
  5    Database & Storage                                                        
  6    Authentication & Permissions                                              
  7    Hosting & Cloud                                                           
  8    CI/CD & Version Control                                                   
  9    Security                                                                  
  10   Caching & CDN                                                             
  11   Error Tracking & Logs                                                     
  12   Monitoring & Alerts                                                       
  13   Testing                                                                   
  14   Scaling                                                                   

Add additional production components discovered during the audit.

------------------------------------------------------------------------

# 4. SYSTEM DESIGN AUDIT

## What to check

Determine whether the project has an intentional design for:

-   Users
-   User journeys
-   Main features
-   Data flow
-   External services
-   Authentication
-   Authorization
-   Database
-   API communication
-   Error handling
-   Deployment

## Inspect

Search for:

-   architecture documentation
-   README architecture sections
-   diagrams
-   route structure
-   feature/module structure
-   service layers
-   data models
-   API contracts

## Proof required

Show:

-   architecture/documentation file path, if available
-   relevant source folders
-   data flow
-   major user flows
-   explanation of how components communicate

## Final result

State:

`VERIFIED / PARTIALLY VERIFIED / PRESENT BUT NOT VERIFIED / MISSING`

Explain why.

------------------------------------------------------------------------

# 5. SYSTEM ARCHITECTURE AUDIT

Check how the application is divided.

Possible layers:

``` text
User
 ↓
Frontend/UI
 ↓
Client-side state/business logic
 ↓
API / Server / Edge Functions
 ↓
Database / External Services
```

Determine whether the actual project follows a similar structure.

## Inspect

-   frontend folders
-   backend folders
-   API routes
-   services
-   repositories
-   database access
-   middleware
-   authentication middleware
-   external API clients

## Proof

For every major flow provide:

``` text
Feature:
Frontend:
API:
Backend:
Database:
External Service:
```

Example:

``` text
Feature: College Search
Frontend: src/pages/CollegeSearch.jsx
API: /api/colleges
Backend: src/server/collegeService.js
Database: colleges table
External Service: Maps API
```

Use the project's real paths instead of this example.

------------------------------------------------------------------------

# 6. FRONTEND AUDIT

Check:

-   pages
-   components
-   routing
-   forms
-   validation
-   state management
-   loading states
-   empty states
-   error states
-   responsive design
-   accessibility
-   API integration
-   authentication UI
-   protected pages
-   reusable components

## Proof

For each major frontend feature provide:

-   file path
-   component name
-   route
-   important function
-   API call if applicable
-   screenshot/test evidence if available

Also verify that the frontend is not only static/mock data.

------------------------------------------------------------------------

# 7. APIs & BACKEND LOGIC AUDIT

Check for:

-   API routes
-   server functions
-   controllers
-   services
-   validation
-   authentication checks
-   authorization checks
-   database operations
-   error handling
-   rate limiting if applicable
-   external API calls
-   sensitive operations being kept server-side

## Test

For each important API:

-   endpoint
-   HTTP method
-   authentication requirement
-   input
-   output
-   success response
-   validation failure
-   unauthorized response
-   server error behavior

## Proof table

  ------------------------------------------------------------------------------------
  Endpoint   Method     Purpose    Auth       Backend    Database/Service   Test
                                              Location                      Result
  ---------- ---------- ---------- ---------- ---------- ------------------ ----------

  ------------------------------------------------------------------------------------

------------------------------------------------------------------------

# 8. DATABASE & STORAGE AUDIT

Check:

-   database provider
-   database type
-   tables/collections
-   relationships
-   primary keys
-   foreign keys
-   indexes
-   constraints
-   migrations
-   storage buckets/files
-   CRUD operations
-   seed data
-   backups if applicable

## Verify actual data flow

For important features prove:

``` text
Frontend
→ API/service
→ Database operation
→ Stored data
→ Response
→ Frontend
```

## Important

Do not mark database integration as verified merely because a database
dependency exists.

Verify that the application actually reads/writes data.

## Proof

Provide:

-   database schema location
-   table names
-   migration files
-   query/service file
-   actual successful operation/test

Do not expose passwords, API keys, tokens, or secrets in the report.

------------------------------------------------------------------------

# 9. AUTHENTICATION & PERMISSIONS AUDIT

Check:

-   sign up
-   login
-   logout
-   password handling
-   session management
-   token/session expiration
-   protected routes
-   user roles
-   admin roles
-   authorization checks
-   password reset if implemented
-   email/OTP verification if implemented

## Test these cases

### Test A --- New user

``` text
Sign up → account created → session established
```

### Test B --- Existing user

``` text
Login → authenticated → dashboard/profile
```

### Test C --- Logout

``` text
Logout → session removed → protected page inaccessible
```

### Test D --- Unauthorized access

Try accessing an admin/protected route without permission.

Expected:

``` text
Access denied / redirect / server-side authorization failure
```

### Test E --- Role protection

If admin functionality exists:

``` text
Normal user → cannot perform admin action
Admin → can perform authorized admin action
```

## Critical security check

Do not trust frontend-only role checks.

Verify authorization on the server/backend/database policy where
applicable.

------------------------------------------------------------------------

# 10. HOSTING & CLOUD AUDIT

Identify:

-   hosting provider
-   frontend hosting
-   backend hosting
-   serverless/edge functions
-   database hosting
-   object/file storage
-   DNS
-   SSL/HTTPS
-   environment configuration

## Inspect

-   deployment configuration
-   hosting configuration
-   build commands
-   output directory
-   environment variables
-   server configuration

## Proof

Provide:

``` text
Production URL:
Hosting provider:
Build command:
Deployment configuration:
Backend deployment:
Database hosting:
HTTPS:
```

Never print secret environment variable values.

------------------------------------------------------------------------

# 11. CI/CD & VERSION CONTROL AUDIT

Check whether the project uses:

-   Git
-   GitHub/GitLab/Bitbucket
-   branches
-   pull requests
-   commit history
-   automated build
-   automated tests
-   deployment pipeline
-   preview deployments
-   production deployment

## Inspect

-   `.git`
-   `.github/workflows`
-   CI configuration
-   deployment configuration
-   package scripts
-   repository structure

## Proof

Show:

``` text
Repository:
Branch strategy:
CI workflow:
Build workflow:
Test workflow:
Deployment workflow:
```

If CI/CD does not exist, clearly report:

`MISSING`

Do not treat manual deployment as CI/CD.

------------------------------------------------------------------------

# 12. SECURITY AUDIT

Perform a basic application security review.

Check:

### Secrets

-   API keys
-   database passwords
-   JWT secrets
-   service-role keys
-   private credentials

Verify that secrets are not hard-coded in frontend source.

### Authentication

-   protected APIs
-   session validation
-   authorization
-   secure cookies/tokens where applicable

### Input validation

Check:

-   forms
-   API inputs
-   query parameters
-   database inputs

### Injection risks

Check for unsafe:

-   SQL construction
-   command execution
-   HTML rendering
-   dynamic code execution

### Browser security

Check relevant:

-   CORS
-   CSP
-   HTTPS
-   secure headers
-   cookie settings

### Database security

Check:

-   row-level security/policies where applicable
-   public tables
-   service-role credentials
-   overly broad permissions

### Dependencies

Check:

-   outdated/high-risk packages
-   lockfile
-   package audit

## Proof

For every security finding provide:

``` text
Finding:
Severity:
Location:
Why it matters:
Evidence:
Recommended fix:
```

Do not expose secret values.

------------------------------------------------------------------------

# 13. CACHING & CDN AUDIT

Check whether the application uses:

-   CDN
-   browser caching
-   server caching
-   API caching
-   static asset caching
-   image optimization
-   edge caching

## Important

If the application does not need custom caching, report that honestly.

Possible result:

`NOT APPLICABLE` or `PRESENT THROUGH HOSTING PLATFORM`

## Proof

Show:

-   hosting/CDN configuration
-   cache headers where available
-   framework configuration
-   static asset behavior

Do not claim caching merely because a hosting provider normally offers
it.

------------------------------------------------------------------------

# 14. ERROR TRACKING & LOGS AUDIT

Check:

-   frontend error handling
-   backend logs
-   server logs
-   database logs
-   structured logging
-   error tracking service
-   error boundaries
-   user-friendly error messages

Examples of services may include:

-   Sentry
-   cloud-provider logs
-   platform logs
-   custom logging

## Proof

Identify:

``` text
Frontend error handling:
Backend logging:
Error tracking service:
Log location:
Production error visibility:
```

If there is only `console.log()` and no production logging strategy,
report that clearly.

------------------------------------------------------------------------

# 15. MONITORING & ALERTS AUDIT

Check for:

-   uptime monitoring
-   performance monitoring
-   application monitoring
-   database monitoring
-   API monitoring
-   error alerts
-   deployment alerts
-   resource alerts

## Proof

Identify:

``` text
Monitoring provider:
Metric:
Dashboard:
Alert:
Trigger:
Recipient/channel:
```

If no monitoring/alerts exist:

`MISSING`

Do not mark this as verified because logs exist.

------------------------------------------------------------------------

# 16. TESTING AUDIT

Check for:

### Unit tests

-   utility functions
-   business logic
-   services

### Integration tests

-   API + database
-   authentication flow
-   external service integration

### End-to-end tests

-   signup
-   login
-   main user journey
-   search
-   CRUD operations
-   logout
-   admin flow if applicable

### Manual testing

Test the real application in the browser.

## Proof table

  Test   Type          Location   Command   Result
  ------ ------------- ---------- --------- -----------
         Unit                               PASS/FAIL
         Integration                        PASS/FAIL
         E2E                                PASS/FAIL
         Manual                             PASS/FAIL

Do not mark testing as complete simply because a test framework
dependency is installed.

------------------------------------------------------------------------

# 17. SCALING AUDIT

Check whether the application can handle increased usage.

Inspect:

-   database indexes
-   pagination
-   lazy loading
-   code splitting
-   image optimization
-   API efficiency
-   connection handling
-   caching
-   serverless/edge architecture
-   background jobs if needed
-   rate limiting
-   database query efficiency

## Important

For a small project, some advanced scaling systems may not be necessary.

Use:

`IMPLEMENTED`

`PARTIALLY IMPLEMENTED`

`NOT YET NEEDED`

or

`MISSING`

based on actual evidence.

Explain the reasoning.

------------------------------------------------------------------------

# 18. ADDITIONAL PRODUCTION CHECKS

Also inspect:

## Performance

-   page load
-   bundle size
-   image size
-   lazy loading
-   unnecessary requests
-   API response time

## Accessibility

-   semantic HTML
-   keyboard navigation
-   labels
-   focus states
-   contrast
-   alt text

## Responsive design

Test:

-   mobile
-   tablet
-   desktop

## SEO

If applicable:

-   title
-   meta description
-   sitemap
-   robots.txt
-   canonical URLs
-   Open Graph metadata

## Data validation

Check both:

-   frontend validation
-   backend/server validation

Never rely only on frontend validation for security.

------------------------------------------------------------------------

# 19. REAL FEATURE TRACE

Select the **5 most important features** of the website.

For each feature, trace the complete path.

Use this format:

``` text
FEATURE #1
Name:

USER ACTION:
↓

FRONTEND:
File:
Component:
Function:

↓

API:
Route:
Method:

↓

BACKEND:
File:
Function:

↓

DATABASE:
Table:
Operation:

↓

EXTERNAL SERVICE:
Service:
Purpose:

↓

RESPONSE:
How the result reaches the frontend:

↓

ERROR HANDLING:
Where errors are handled:

↓

AUTHORIZATION:
How access is controlled:

↓

PROOF:
Exact evidence:
```

Repeat for five major features.

This is one of the most important parts of the audit because it proves
that the website is actually connected end-to-end.

------------------------------------------------------------------------

# 20. PROOF REQUIREMENTS

For every verified component, provide at least one concrete proof.

Acceptable proof includes:

-   exact source file path
-   component/function name
-   API endpoint
-   database table
-   migration
-   configuration file
-   CI workflow
-   deployment configuration
-   test file
-   successful test result
-   browser test result
-   network request evidence
-   database operation evidence
-   hosting dashboard evidence
-   monitoring dashboard evidence
-   relevant logs

Do not use vague statements such as:

> "The website probably has authentication."

Instead:

> `VERIFIED — Authentication is implemented in [actual path], the login flow calls [actual route/service], and the protected dashboard rejects unauthenticated access.`

------------------------------------------------------------------------

# 21. EVIDENCE LEVELS

Use these levels:

### Level 0 --- No Evidence

Feature was not found.

### Level 1 --- Code Evidence

Relevant code/configuration exists.

### Level 2 --- Integration Evidence

The components are connected.

### Level 3 --- Runtime Evidence

The feature was executed successfully.

### Level 4 --- Production Evidence

The deployed production system was tested successfully.

Use the highest level that can actually be proven.

------------------------------------------------------------------------

# 22. FINAL SCORECARD

Create this table after completing the audit.

  ------------------------------------------------------------------------------------------
  Area                Status        Evidence Location   Runtime   Production   Missing/Fix
                                       Level            Tested?   Tested?      
  ------------------- --------- ------------ ---------- --------- ------------ -------------
  System Design                                                                

  System Architecture                                                          

  Frontend                                                                     

  APIs & Backend                                                               

  Database & Storage                                                           

  Authentication                                                               

  Hosting & Cloud                                                              

  CI/CD & Git                                                                  

  Security                                                                     

  Caching/CDN                                                                  

  Error Tracking/Logs                                                          

  Monitoring/Alerts                                                            

  Testing                                                                      

  Scaling                                                                      
  ------------------------------------------------------------------------------------------

------------------------------------------------------------------------

# 23. FINAL AUDIT REPORT

At the end, generate these sections:

## A. Executive Summary

Explain in simple language whether the website is:

-   prototype
-   functional application
-   production-ready
-   partially production-ready

Give the main reasons.

## B. What Is Already Implemented

List every verified component with evidence.

## C. What Is Partially Implemented

Explain exactly what exists and what is missing.

## D. What Is Missing

List missing production components.

## E. Security Problems

List security issues from highest to lowest severity.

## F. Bugs Found

List:

-   bug
-   location
-   reproduction steps
-   expected behavior
-   actual behavior

## G. Performance Problems

List performance issues and evidence.

## H. Testing Results

Summarize all tests and their results.

## I. Architecture Diagram

Create a simple text diagram based on the REAL project:

``` text
User
  ↓
Frontend
  ↓
API / Backend
  ↓
Database
  ↓
External Services
```

Replace this with the actual architecture discovered during the audit.

## J. Production Readiness

Give a final status:

``` text
PRODUCTION READY
```

or

``` text
NEEDS FIXES BEFORE PRODUCTION
```

or

``` text
PROTOTYPE / DEVELOPMENT STAGE
```

Explain the decision.

------------------------------------------------------------------------

# 24. IMPORTANT --- DO NOT FAKE THE AUDIT

The final report MUST NOT say a component exists simply because:

-   a package is installed
-   a folder exists
-   a button exists
-   a UI screen exists
-   a comment says it exists
-   an environment variable name exists
-   a README claims it exists

Verify the implementation and, where possible, execute it.

------------------------------------------------------------------------

# 25. FINAL OUTPUT FORMAT

Return the completed audit in this structure:

``` text
# Website Production Audit

## Project Overview

## Overall Status

## Master Production Stack Table

## 1. System Design

## 2. System Architecture

## 3. Frontend

## 4. APIs & Backend

## 5. Database & Storage

## 6. Authentication & Permissions

## 7. Hosting & Cloud

## 8. CI/CD & Version Control

## 9. Security

## 10. Caching & CDN

## 11. Error Tracking & Logs

## 12. Monitoring & Alerts

## 13. Testing

## 14. Scaling

## 15. Additional Production Checks

## 16. Five End-to-End Feature Traces

## 17. Bugs Found

## 18. Security Findings

## 19. Missing Components

## 20. Evidence Summary

## 21. Final Production Readiness Decision
```

------------------------------------------------------------------------

# 26. MOST IMPORTANT QUESTION

At the end answer this exact question:

> **"If I remove the AI-generated code and look only at the engineering
> implementation, does this website actually contain the production
> systems required to operate reliably?"**

Answer:

-   YES
-   PARTIALLY
-   NO

Then explain the answer using the evidence collected during this audit.

------------------------------------------------------------------------

# 27. AUDIT PRINCIPLE

**AI-generated code is not proof of a production system.**

A production website is proven by:

``` text
Architecture
+
Implementation
+
Integration
+
Security
+
Data
+
Deployment
+
Testing
+
Monitoring
+
Operational evidence
```

The purpose of this audit is to determine exactly which of these exist
in the current website and prove where/how they are being used.
