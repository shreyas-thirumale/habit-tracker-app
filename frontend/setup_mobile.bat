@echo off
echo ========================================
echo Habit Quest Mobile Setup Script
echo ========================================

echo.
echo Checking Flutter installation...
flutter --version

echo.
echo Checking Flutter doctor...
flutter doctor

echo.
echo Getting dependencies...
flutter pub get

echo.
echo ========================================
echo Setup Complete!
echo ========================================
echo.
echo Next steps:
echo 1. Install Android Studio from: https://developer.android.com/studio
echo 2. During installation, make sure to install Android SDK
echo 3. Create an Android Virtual Device (AVD) in Android Studio
echo 4. Run: flutter doctor
echo 5. Run: flutter build apk --debug
echo.
echo For iOS development (Mac only):
echo 1. Install Xcode from Mac App Store
echo 2. Run: flutter build ios --debug
echo.
pause 