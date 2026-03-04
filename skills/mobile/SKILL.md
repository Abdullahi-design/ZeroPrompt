---
name: mobile
description: Mobile app development with React Native, Expo, Flutter, or native iOS/Android. Auto-loads when detecting mobile project structures, app.json, pubspec.yaml, or .xcodeproj files.
allowed-tools: Read, Write, Bash, Grep, Glob
---

# Mobile Development

## Platform Detection

Identify the platform before taking any action:

- **React Native (bare):** `react-native.config.js`, `android/` + `ios/` directories, `react-native` in package.json
- **Expo:** `app.json` or `app.config.js` with `expo` key, `expo` in package.json
- **Flutter:** `pubspec.yaml` with `flutter` SDK, `lib/main.dart`, `android/` + `ios/` directories
- **Native iOS:** `.xcodeproj` or `.xcworkspace`, `Info.plist`, Swift/Objective-C source files
- **Native Android:** `build.gradle`, `AndroidManifest.xml`, Kotlin/Java source files

## Build & Run Commands

### React Native (bare)
- `npx react-native start` — start Metro bundler
- `npx react-native run-ios` — build and run on iOS simulator
- `npx react-native run-android` — build and run on Android emulator
- `cd ios && pod install` — install iOS native dependencies (required after adding native modules)

### Expo
- `npx expo start` — start dev server
- `npx expo start --ios` — start on iOS simulator
- `npx expo start --android` — start on Android emulator
- `npx expo prebuild` — generate native projects (Expo bare workflow)
- `eas build` — build with EAS Build (production)

### Flutter
- `flutter run` — run on connected device/emulator
- `flutter run -d chrome` — run as web app
- `flutter build apk` — build Android APK
- `flutter build ios` — build iOS (requires macOS + Xcode)
- `flutter pub get` — install dependencies
- `flutter test` — run tests

## Navigation Patterns

- **React Navigation** (React Native): stack, tab, and drawer navigators. Define screens in a central navigator config.
- **Go Router / Navigator 2.0** (Flutter): declarative routing. Define routes in a router config.
- Keep navigation logic separate from screen components.
- Deep linking: define URL schemes early — retrofitting is painful.
- Handle back button behavior explicitly on Android.

## State Management

### React Native
- Local state (`useState`) → Context → Zustand/Redux (same escalation as web React)
- For server state, use React Query / TanStack Query — same as web.
- AsyncStorage for simple persistence, MMKV for performance-critical storage.

### Flutter
- Local state (`setState`) → Provider / Riverpod → BLoC (escalation path)
- Use `SharedPreferences` for simple key-value persistence.
- Use `sqflite` or `Hive` for local database needs.

## Common Pitfalls

- **Expo vs bare workflow:** Expo managed workflow cannot use custom native modules. If native code is needed, eject or use Expo prebuild.
- **iOS signing:** Builds fail without proper provisioning profiles. Use Xcode's automatic signing for development.
- **Android permissions:** Declare permissions in `AndroidManifest.xml` AND request at runtime for sensitive permissions.
- **Safe area:** Always handle notches, home indicators, and status bars. Use `SafeAreaView` (RN) or `SafeArea` (Flutter).
- **Keyboard handling:** Test forms with the keyboard open. Use `KeyboardAvoidingView` (RN) or scroll controllers (Flutter).
- **Large lists:** Use `FlatList`/`SectionList` (RN) or `ListView.builder` (Flutter) — never render all items at once.
- **Native module linking:** After installing a package with native code, run `cd ios && pod install` (RN) or `flutter pub get` (Flutter).

## Testing

- **React Native:** Jest for unit tests, React Native Testing Library for component tests, Detox for E2E.
- **Flutter:** `flutter test` for unit/widget tests, `flutter test integration_test/` for integration tests.
- Test on both platforms — behavior differs between iOS and Android.
- Test with different screen sizes and orientations.
