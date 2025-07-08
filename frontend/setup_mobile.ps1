Write-Host "========================================" -ForegroundColor Green
Write-Host "Habit Quest Mobile Setup Script" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green

Write-Host ""
Write-Host "Checking Flutter installation..." -ForegroundColor Yellow
flutter --version

Write-Host ""
Write-Host "Checking Flutter doctor..." -ForegroundColor Yellow
flutter doctor

Write-Host ""
Write-Host "Getting dependencies..." -ForegroundColor Yellow
flutter pub get

Write-Host ""
Write-Host "========================================" -ForegroundColor Green
Write-Host "Setup Complete!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host ""
Write-Host "Next steps:" -ForegroundColor Cyan
Write-Host "1. Install Android Studio from: https://developer.android.com/studio" -ForegroundColor White
Write-Host "2. During installation, make sure to install Android SDK" -ForegroundColor White
Write-Host "3. Create an Android Virtual Device (AVD) in Android Studio" -ForegroundColor White
Write-Host "4. Run: flutter doctor" -ForegroundColor White
Write-Host "5. Run: flutter build apk --debug" -ForegroundColor White
Write-Host ""
Write-Host "For iOS development (Mac only):" -ForegroundColor Cyan
Write-Host "1. Install Xcode from Mac App Store" -ForegroundColor White
Write-Host "2. Run: flutter build ios --debug" -ForegroundColor White
Write-Host ""
Read-Host "Press Enter to continue..." 