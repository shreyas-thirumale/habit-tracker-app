# Mobile Build Guide for Habit Quest

## Prerequisites

### For Android Development:
1. Install [Android Studio](https://developer.android.com/studio)
2. Install Android SDK (comes with Android Studio)
3. Create an Android Virtual Device (AVD) for testing

### For iOS Development (Mac only):
1. Install Xcode from Mac App Store
2. Install iOS Simulator

## Build Commands

### 1. Check Flutter Setup
```bash
flutter doctor
```

### 2. Get Dependencies
```bash
flutter pub get
```

### 3. Build for Android

#### Debug Build (for testing):
```bash
flutter build apk --debug
```

#### Release Build (for production):
```bash
flutter build apk --release
```

#### App Bundle (recommended for Play Store):
```bash
flutter build appbundle --release
```

### 4. Build for iOS (Mac only)

#### Debug Build:
```bash
flutter build ios --debug
```

#### Release Build:
```bash
flutter build ios --release
```

### 5. Run on Device/Simulator

#### Android:
```bash
# List available devices
flutter devices

# Run on connected device or emulator
flutter run

# Run on specific device
flutter run -d <device-id>
```

#### iOS:
```bash
# Run on iOS Simulator
flutter run -d ios

# Run on connected iPhone
flutter run -d <device-id>
```

## Testing Your App

### Android Testing:
1. Connect Android device via USB
2. Enable Developer Options and USB Debugging
3. Run: `flutter run`

### iOS Testing:
1. Open iOS Simulator or connect iPhone
2. Run: `flutter run -d ios`

## Deployment

### Android Play Store:
1. Build app bundle: `flutter build appbundle --release`
2. Upload to Google Play Console
3. File location: `build/app/outputs/bundle/release/app-release.aab`

### iOS App Store:
1. Build iOS app: `flutter build ios --release`
2. Open Xcode and archive the project
3. Upload to App Store Connect

## Troubleshooting

### Common Issues:

1. **Android SDK not found:**
   - Install Android Studio
   - Set ANDROID_HOME environment variable

2. **iOS build fails:**
   - Make sure Xcode is installed
   - Run: `sudo xcode-select --switch /Applications/Xcode.app`

3. **Firebase issues:**
   - Ensure firebase_options.dart is up to date
   - Run: `flutterfire configure`

4. **Permission issues:**
   - Check AndroidManifest.xml for required permissions
   - Check Info.plist for iOS permissions

## App Configuration

### Current Settings:
- **App Name:** Habit Quest
- **Android Package:** com.habitquest.app
- **iOS Bundle ID:** com.example.frontend (needs update)
- **Firebase:** Configured for both platforms

### Recommended Updates:
1. Update iOS Bundle ID to match Android
2. Add app icons for both platforms
3. Configure signing for release builds

## Next Steps

1. Install Android Studio
2. Test on Android emulator
3. Configure app signing for release
4. Add app icons and splash screen
5. Test on physical devices
6. Prepare for store submission 