# Habit Tracker App – Dev Setup Guide

This project uses Flutter (frontend) and Firebase (backend). Firebase is already configured. `firebase_options.dart` is present in the frontend folder, so no Firebase linking is needed by team members.

## 🏗️ Project Architecture

The app follows a **feature-based architecture** with clean separation of concerns:

```
frontend/lib/
├── features/                    # Feature-based modules
│   ├── auth/                   # Authentication feature
│   │   ├── presentation/       # UI layer
│   │   │   ├── pages/         # Screens (login, signup)
│   │   │   └── widgets/       # Feature-specific UI components
│   │   └── services/          # Business logic
│   ├── habits/                # Habits management feature
│   │   ├── data/              # Data models & repositories
│   │   ├── domain/            # Business rules & entities
│   │   ├── presentation/      # UI layer
│   │   └── services/          # Business logic
│   ├── companion/              # Virtual companion feature
│   │   ├── presentation/      # UI layer
│   │   └── services/          # Companion logic
│   ├── friends/                # Social features
│   │   ├── presentation/      # UI layer
│   │   └── services/          # Friend management
│   └── agent/                  # AI agent feature
│       ├── data/              # AI service integrations
│       ├── presentation/      # Chat UI
│       └── services/          # AI logic
├── shared_components/          # Reusable UI components
│   ├── auth_*.dart            # Authentication UI components
│   ├── bottom_nav_bar.dart    # Navigation
│   ├── button.dart            # Common buttons
│   └── ...                    # Other shared components
├── services/                   # Core app services
├── providers/                  # State management
├── routes/                     # Navigation routing
└── utils/                      # Utility functions
```

### **Key Benefits of This Architecture:**

1. **Separation of Concerns** - UI, business logic, and data are clearly separated
2. **Scalability** - Easy to add new features without affecting existing code
3. **Maintainability** - Each feature is self-contained and easy to understand
4. **Team Collaboration** - Multiple developers can work on different features
5. **Reusability** - Shared components can be used across features
6. **Testing** - Each layer can be tested independently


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