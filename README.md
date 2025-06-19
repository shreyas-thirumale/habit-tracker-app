# Habit Tracker App – Dev Setup Guide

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