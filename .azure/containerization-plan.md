# Containerization Plan - Habit Tracker App

## Goal
Setup Dockerfiles for the project to run inside of containers for deployment to cloud platforms.

## List of Services to be Containerized

### 1. **Backend - Firebase Cloud Functions** 
- **Path**: `backend/functions/`
- **Language**: Node.js (JavaScript)
- **Version**: Node 22
- **Entry Point**: `index.js`
- **Port**: 3000 (Firebase emulator), 5001 (Functions)
- **Dependencies**: 
  - firebase-admin: ^12.6.0
  - firebase-functions: ^6.0.1
  - OpenAI integration
- **Configuration**: Uses Firebase config (will need Firebase credentials passed via environment variables)

### 2. **Frontend - Flutter Web Application**
- **Path**: `frontend/`
- **Language**: Dart (Flutter)
- **Entry Point**: Flutter web build
- **Port**: 80/443 (web server)
- **Key Dependencies**:
  - Firebase Auth, Firestore, Messaging
  - Google Sign-In
  - Audio players
  - UI components (Google Fonts, Cupertino Icons)
- **Configuration**: Firebase options are generated from Firebase CLI (googleServicesJson for Android, GoogleService-Info.plist for iOS)

## Execution Steps

### Step 1: Prerequisites Check ✓
- [x] Docker is installed and running (Docker version 28.0.4)
- [ ] Docker daemon is running

### Step 2: Code Readiness Check

#### Configuration Analysis:
**Backend (Node.js Functions)**:
- Uses `functions.config().openai.key` for OpenAI API - needs environment variable
- Uses Firebase Admin SDK - needs GOOGLE_APPLICATION_CREDENTIALS or Firebase config
- Firebase initialization is automatic (no hardcoded URLs detected)

**Frontend (Flutter)**:
- Uses auto-generated `firebase_options.dart` with embedded Firebase config (this is expected)
- No hardcoded API URLs detected
- Backend API calls through Firebase (Cloud Firestore, Auth)

**Required Environment Variables for Docker**:
```
Backend:
- FIREBASE_CONFIG_FILE (path to service account JSON)
- OPENAI_API_KEY
- NODE_ENV (development/production)

Frontend:
- FIREBASE_WEB_API_KEY
- FIREBASE_AUTH_DOMAIN
- FIREBASE_PROJECT_ID
(These will be baked into the build via google-services.json)
```

### Step 3: Dockerfile Generation

**For Backend**: Multi-stage build for Node.js
- Stage 1: Install dependencies
- Stage 2: Copy app and run Firebase functions

**For Frontend**: Flutter web build
- Build Flutter web application
- Serve with Nginx or Node.js

### Step 4: Build Docker Images
```bash
# Backend
docker build -t habit-tracker-backend:1.0.0 backend/functions/

# Frontend
docker build -t habit-tracker-frontend:1.0.0 frontend/
```

### Step 5: Summary
- List created Dockerfiles
- Document required environment variables
- Provide deployment commands

## Next Steps
1. Generate Dockerfiles for both services
2. Create docker-compose.yml (optional for local testing)
3. Build and test images
4. Push to container registry (Docker Hub, ACR, etc.)
