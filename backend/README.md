# Backend Setup and Deployment

## Firestore Security Rules

The tracker page was experiencing permission errors due to missing Firestore security rules. This has been fixed by adding proper security rules.

### Deploy Firestore Rules

To deploy the Firestore security rules and fix the permission issues:

#### Option 1: Using the provided scripts
```bash
# Windows (PowerShell)
.\deploy_firestore.ps1

# Windows (Command Prompt)
deploy_firestore.bat

# Linux/Mac
firebase deploy --only firestore
```

#### Option 2: Manual deployment
```bash
# Navigate to the backend directory
cd backend

# Deploy only Firestore rules and indexes
firebase deploy --only firestore
```

### What the rules do:

1. **User Authentication**: Only authenticated users can access their data
2. **Data Isolation**: Users can only read/write their own user documents
3. **Subcollections**: Users can access their own checkins, progress, and goals subcollections
4. **Security**: Prevents unauthorized access to other users' data

## Files Added:

- `firestore.rules` - Security rules for Firestore
- `firestore.indexes.json` - Database indexes for better performance
- `deploy_firestore.bat` - Windows batch script for deployment
- `deploy_firestore.ps1` - PowerShell script for deployment

## Tracker Page Fixes

The tracker page has been improved with:

1. **Better Error Handling**: Graceful handling of Firestore permission errors
2. **Offline Support**: Local state management when Firestore is unavailable
3. **User Feedback**: Clear error messages and retry options
4. **Fallback Mechanisms**: Works even when AI services are down

## AI Service Improvements

The AI services now have:

1. **Quota Handling**: Graceful fallback when OpenAI API quota is exceeded
2. **Enhanced Fallbacks**: More comprehensive rule-based responses
3. **Better Error Messages**: Clear logging of API issues
4. **Offline Functionality**: Works without internet connection

## Testing the Fixes

After deploying the Firestore rules:

1. Restart your Flutter app
2. Navigate to the tracker page
3. The permission errors should be resolved
4. AI features will work with fallbacks if quota is exceeded

## Troubleshooting

If you still see permission errors:

1. Make sure you're logged in to Firebase CLI: `firebase login`
2. Check your project ID: `firebase projects:list`
3. Verify the rules were deployed: `firebase firestore:rules:get`
4. Check the Firebase Console to see if rules are active

## Next Steps

1. Deploy the Firestore rules using one of the methods above
2. Test the tracker page functionality
3. Monitor the console for any remaining errors
4. Consider upgrading your OpenAI API plan if you need more quota 