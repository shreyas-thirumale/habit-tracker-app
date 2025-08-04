Write-Host "Deploying Firestore rules and indexes..." -ForegroundColor Green
firebase deploy --only firestore
Write-Host "Deployment complete!" -ForegroundColor Green
Read-Host "Press Enter to continue" 