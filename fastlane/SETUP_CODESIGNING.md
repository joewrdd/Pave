# Code-signing setup

One-time setup for iOS (Match) and Android (keystore). Per-org work — once
you've done this for one project under your org, future projects share the
same Match repo.

---

## iOS — Fastlane Match

### Why Match
Match stores your certs and provisioning profiles in a private git repo,
encrypted. Every team member gets the same signing identity from a single
shared source — no more manual cert wrangling.

### One-time org setup

```bash
# 1. Create an empty PRIVATE GitHub repo for certs.
#    Suggested name: <your-org>/ios-certs
#    Add this URL to fastlane/Matchfile.

# 2. Initialize Match (interactive — answer prompts):
cd fastlane
fastlane match init

# 3. Generate distribution cert + provisioning profile:
fastlane match appstore

# 4. Generate development cert (for local dev builds):
fastlane match development
```

Match will prompt for a `MATCH_PASSWORD` — pick a strong passphrase and
share it with your team via your password manager.

### Per-developer setup

```bash
# Clone happens automatically on first match call.
# Set the env var (or add to ~/.bashrc / ~/.zshrc):
export MATCH_PASSWORD='your-team-passphrase'

# Pull current certs:
cd fastlane
fastlane certificates    # alias for `match` (readonly)
```

### CI setup

Add these GitHub Secrets to your repo:
- `MATCH_PASSWORD` — passphrase from above.
- `MATCH_GIT_BASIC_AUTHORIZATION` — base64 of `username:personal_access_token`
  (PAT must have `repo` scope on the certs repo).
- `APPLE_ID` — Apple Developer account email.
- `APP_STORE_CONNECT_API_KEY_KEY` / `_KEY_ID` / `_ISSUER_ID` — for
  TestFlight / App Store uploads.

---

## Android — Keystore

### One-time setup

```bash
# Generate an upload keystore (NOT the Play Store signing key — that's
# managed by Play App Signing now):
keytool -genkey -v \
  -keystore upload.keystore \
  -alias upload \
  -keyalg RSA \
  -keysize 2048 \
  -validity 10000 \
  -storepass <strong-password> \
  -keypass <strong-password> \
  -dname "CN=Pave, OU=Engineering, O=com.pave, L=, S=, C=US"

# Move it OUTSIDE the repo (it's gitignored, but mistakes happen):
mv upload.keystore ~/.keystores/pave-upload.keystore
```

### Per-developer setup

Add to `android/key.properties` (gitignored — see `.gitignore`):

```properties
storePassword=<strong-password>
keyPassword=<strong-password>
keyAlias=upload
storeFile=/Users/<you>/.keystores/pave-upload.keystore
```

`android/app/build.gradle.kts` already reads from this file. If you don't
have a keystore configured, debug builds still work; release builds fail
with a clear error.

### CI setup

Add these GitHub Secrets:
- `ANDROID_KEYSTORE_B64` — base64-encoded keystore
  (`base64 -i upload.keystore | tr -d '\n'`).
- `ANDROID_KEYSTORE_PASSWORD`
- `ANDROID_KEY_ALIAS`
- `ANDROID_KEY_PASSWORD`
- `PLAY_STORE_SERVICE_ACCOUNT_JSON` — for `upload_to_play_store`.

The `release.yml` workflow already references these.

---

## Sanity check

After setup, both should work locally:

```bash
flutter build ios --release
flutter build appbundle --release
```

If iOS asks for a password, that's your Mac keychain unlocking the cert.
If Android complains about missing keystore, double-check `key.properties`.
