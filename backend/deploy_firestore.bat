@echo off
echo Deploying Firestore rules and indexes...
firebase deploy --only firestore
echo Deployment complete!
pause 