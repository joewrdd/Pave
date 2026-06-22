# Pave — Setup

Post-generation setup walkthrough. Most of this needs to happen ONCE per
project; a few items are per-environment.

---

## 1. Firebase (required for: push, crashlytics, remote config)

```bash
# Install the FlutterFire CLI globally:
dart pub global activate flutterfire_cli

# Authenticate with Firebase:
firebase login

# Generate platform configs:
flutterfire configure --project=<your-firebase-project-id>
```

This replaces `lib/firebase_options.dart` with real platform-specific options.

> **Without Firebase** the app boots fine — `Firebase.initializeApp()` in
> `main.dart` is wrapped in try/catch and logs a warning. Push, Remote
> Config, and Firebase-based Crashlytics features will be unavailable.

---

## 2. Sentry (crash reporting)

1. Create a project at https://sentry.io.
2. Project Settings → Client Keys (DSN) → copy the DSN.
3. Add to `.env.production` (and `.env.staging` if used):

   ```
   SENTRY_DSN=https://abc123@o0.ingest.sentry.io/0
   FEATURE_CRASH_REPORTING=true
   ```

4. After release builds, upload debug symbols:

   ```bash
   sentry-cli upload-dif build/symbols
   ```

> Without `SENTRY_DSN` set, `CrashReporter.init` no-ops gracefully — no
> manual debug-vs-prod branch needed.

---

## 3. Sign in with Google / Apple

### iOS

1. Open `ios/Runner/Info.plist`.
2. Replace placeholder URL schemes for Google sign-in.
3. In Xcode, enable "Sign in with Apple" capability for the Runner target.

### Android

1. Get your debug + release SHA-1 fingerprints (Firebase Console will show
   you how, or `cd android && ./gradlew signingReport`).
2. Add fingerprints in Firebase Console → Project Settings → Android.
3. Re-run `flutterfire configure` to regenerate `google-services.json`.

---

## 4. Code-signing (release builds)

### iOS — Match (Fastlane)

```bash
cd fastlane
fastlane match init
fastlane match appstore
```

Fastlane Match stores certs/profiles in a private git repo. See
`fastlane/SETUP_CODESIGNING.md` for the full walkthrough.

### Android — Keystore

1. Generate a keystore: `keytool -genkey -v -keystore upload.keystore ...`.
2. Add to `android/key.properties` (gitignored):
   ```
   storePassword=...
   keyPassword=...
   keyAlias=upload
   storeFile=../upload.keystore
   ```
3. `android/app/build.gradle.kts` already references this file.

---

## 5. Environment files

```bash
cp .env.example .env.development
cp .env.example .env.staging       # uncomment in pubspec.yaml assets:
cp .env.example .env.production    # uncomment in pubspec.yaml assets:
```

Fill in real values per environment. None of these are committed (see `.gitignore`).

---

## 6. Codegen (freezed models)

After generating new freezed/json_serializable models:

```bash
dart run build_runner build --delete-conflicting-outputs
```

Or watch mode during active development:

```bash
dart run build_runner watch --delete-conflicting-outputs
```

---

## 7. Native splash + launcher icons

```bash
# After replacing assets/icons/splash/* with your brand:
dart run flutter_native_splash:create --path=splash.yaml

# After replacing assets/icons/app_icon.png with your brand:
dart run flutter_launcher_icons
```
