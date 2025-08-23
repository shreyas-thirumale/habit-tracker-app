# Habit Tracker App – Dev Setup Guide

[![Synthetic Monitoring](https://github.com/${{ github.repository }}/workflows/Synthetic%20Monitoring/badge.svg)](https://github.com/${{ github.repository }}/actions/workflows/synthetic.yml)

This project uses Flutter (frontend) and Firebase (backend). Firebase is already configured. `firebase_options.dart` is present in the frontend folder, so no Firebase linking is needed by team members.

## Prerequisites

For macOS:
- Flutter SDK: https://flutter.dev/docs/get-started/install
- Node.js (v18+): https://nodejs.org
- Firebase CLI: npm install -g firebase-tools
- CocoaPods (for iOS builds): brew install cocoapods

For Windows:
- Flutter SDK: https://flutter.dev/docs/get-started/install
- Node.js (v18+): https://nodejs.org
- Firebase CLI: npm install -g firebase-tools

## Frontend Setup

cd frontend  
flutter pub get  
flutter run -d chrome

(firebase_options.dart is already present — do not run flutterfire configure)

## Backend Setup

cd backend/functions  
npm install

To test backend functions locally (optional):  
firebase emulators:start

To deploy (if authorized):  
firebase deploy --only functions

## Notes

Do not run flutterfire configure — it’s already done.  
Do not modify Firebase project unless you're the owner.  
Use existing firebase_options.dart to connect to Firebase.  
Backend logic (like GPT agent) is written in backend/functions/index.js.

## Synthetic Monitoring

This project includes automated synthetic monitoring using Playwright to test the critical user journey across staging and production environments.

### Local Testing

To run the synthetic monitoring tests locally:

```bash
cd monitoring
npm install
npx playwright install
BASE_URL="http://localhost:5173" npm test
```

### Required GitHub Actions Secrets

The following secrets must be configured in your GitHub repository settings:

- **`STAGING_URL`** - Your staging environment URL (e.g., https://your-app-staging.web.app)
- **`PROD_URL`** - Your production environment URL (e.g., https://your-app-prod.web.app)  
- **`SLACK_WEBHOOK_URL`** - (Optional) Slack webhook URL for failure notifications
- **`TEST_EMAIL`** - (Optional) Test account email in Firebase Auth for full happy path testing
- **`TEST_PASSWORD`** - (Optional) Test account password in Firebase Auth for full happy path testing

### Monitoring Schedule

- Runs automatically every 30 minutes via cron
- Triggers on every push to main branch and changes under `monitoring/**`
- Can be manually triggered via workflow_dispatch
- Tests both staging and production environments in parallel
- Provides detailed test results, screenshots, and HTML reports as artifacts
- Slack notifications on failure (when webhook configured)