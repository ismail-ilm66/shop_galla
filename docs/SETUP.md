# Galla R1: build and release setup

Galla runs with no setup at all: `flutter run` gives a working app with
everything on the phone. Three things need project accounts and are
switched on per build; without them the app says so (Backup) or quietly
does without (crash reports, feedback email):

| Feature | Needs | Without it |
| --- | --- | --- |
| Google Drive backup | OAuth client, `GALLA_GOOGLE_SERVER_CLIENT_ID` | Backup screen says backup isn't set up; data stays on the phone |
| Crash reports and analytics | `android/app/google-services.json` | Off; nothing is sent |
| Send feedback by email | `GALLA_FEEDBACK_EMAIL` | Send feedback opens the share sheet instead |
| Release build for Play | `android/key.properties` + upload keystore | Signed with the debug key: installs on phones for testing, but Play rejects the upload |

None of these files or values are in git (`.gitignore` covers
`google-services.json`, `key.properties`, `*.jks`, `*.keystore`).

## 1. Tools

- Flutter 3.38.9 (Dart 3.10.8), Java 17, Android SDK with platform 36.
- Kotlin 2.3.21 and AGP 8.11.1 come from `android/settings.gradle.kts`.
- `flutter pub get`, then `dart run build_runner build -d` after changing
  Drift tables.

## 2. Build-time settings (`--dart-define`)

| Name | Value | Used for |
| --- | --- | --- |
| `GALLA_GOOGLE_SERVER_CLIENT_ID` | The **Web** OAuth client ID, `…apps.googleusercontent.com` | Google sign-in for Drive backup (section 4) |
| `GALLA_FEEDBACK_EMAIL` | The support address | More → Send feedback opens the email app to it |
| `GALLA_SEED` | e.g. `5000` | Debug / profile only: fills a 5,000-entry ledger for speed checks (section 7). Ignored in release builds |

Keep them in a file that isn't committed, e.g. `config/release.json`:

```json
{
  "GALLA_GOOGLE_SERVER_CLIENT_ID": "1234-abc.apps.googleusercontent.com",
  "GALLA_FEEDBACK_EMAIL": "support@example.com"
}
```

and build with `--dart-define-from-file=config/release.json`.

## 3. Release signing

Create the upload key once and keep it safe (losing it means asking Google
to reset it):

```sh
keytool -genkeypair -v -keystore ~/keys/galla-upload.jks -alias upload \
  -keyalg RSA -keysize 2048 -validity 10000
```

`android/key.properties` (paths are relative to `android/`, or absolute):

```properties
storeFile=/Users/you/keys/galla-upload.jks
storePassword=…
keyAlias=upload
keyPassword=…
```

Without this file a release build is signed with the debug key and Gradle
prints *"WARNING: no android/key.properties…"*. That APK installs and runs
like the real one, so it's fine for testing, but Google Play refuses
debug-signed uploads. Create the upload key before the first upload, and
don't hand out debug-signed builds: an install signed with one key can't be
updated by a build signed with another (users would have to uninstall and
lose their data).

Build the Play upload:

```sh
flutter build appbundle --release \
  --dart-define-from-file=config/release.json \
  --obfuscate --split-debug-info=build/symbols
```

- `--obfuscate --split-debug-info` makes the Dart code about 2 MB smaller.
  Keep `build/symbols` for each release: Crashlytics needs it to read stack
  traces (section 5).
- R8 shrinking is on for release (`android/app/proguard-rules.pro`).
- Sizes measured at M10: app bundle 82.8 MB for all ABIs. Play serves one
  ABI: arm64 is 49.9 MB installed and about 23.5 MB to download (brief
  target < 30 MB). Most of it is ML Kit's on-device text and barcode
  models, which are kept in the app so scanning works offline.
- Raise `version:` in `pubspec.yaml` (`1.0.0+1` → `1.0.1+2`) for every
  upload.

## 4. Google Drive backup

Backups go to the app's hidden Drive folder (`appDataFolder`, scope
`drive.appdata`): the user's own Drive files are never visible to Galla.

1. In Google Cloud Console, create or pick a project and **enable the
   Google Drive API**.
2. **OAuth consent screen**: app name Galla, support email, and add the
   scope `https://www.googleapis.com/auth/drive.appdata`. Publish the app
   (Testing mode only lets listed test users sign in). Check the scope's
   classification shown there; Google may ask for verification before
   release.
3. **Credentials → OAuth client ID → Android**, package
   `com.swtnoa.shopgalla`, one client for each SHA-1 that will sign the app:
   - Play App Signing key (Play Console → Test and release → App
     integrity), the one that signs what users install,
   - the upload key: `keytool -list -v -keystore ~/keys/galla-upload.jks`,
   - the debug key, for testing: `keytool -list -v -keystore
     ~/.android/debug.keystore -storepass android`.
4. **Credentials → OAuth client ID → Web application** (no URLs needed).
   Its client ID is `GALLA_GOOGLE_SERVER_CLIENT_ID`.
5. Build with the define. More → Backup now shows Connect Google.

Check: Connect, Back up now, uninstall, reinstall, Welcome → *I have a
backup · Restore*. Entries, photos, edit history and trash come back
(brief §14).

## 5. Crash reports and analytics (Firebase)

1. Create a Firebase project (Analytics on), add the Android app
   `com.swtnoa.shopgalla`, and download `google-services.json` to
   `android/app/google-services.json`.
2. That's all for the build: Gradle applies the Google services and
   Crashlytics plugins only when the file is there, and the app starts
   Firebase only when the build carries it.
3. Crash collection is off in debug builds. Galla sends no names, phone
   numbers or amounts: only crashes, a few counts (backup done, restore
   done, items imported, review prompt) and failed automatic backups.
   There is no advertising ID: the AD_ID and Ad Services permissions are
   removed in the manifest and ad signals are off.
4. With `--obfuscate`, upload the symbols after each release build:

   ```sh
   firebase crashlytics:symbols:upload --app=<Firebase Android app ID> build/symbols
   ```

5. Play Console data safety form: crash logs and app interactions
   (diagnostics, analytics), not shared, not linked to the user; plus the
   Google account email for Drive backup, kept on the phone.

## 6. Play listing and policy

- Listings (brief §11): Pakistan and India "Galla: Shop Khata & Udhaar
  Book"; default (global) "Galla: Shop Ledger & Credit Book".
- No ads SDK, no loan words in the app or listing, no competitor names.
- Permissions in the release manifest: camera, microphone, notifications
  (asked when first needed), plus fingerprint, network state, boot
  completed, wake lock, vibrate and foreground service for the nightly
  backup job (no prompts). No contacts, SMS,
  location or storage permission: contacts are picked one at a time with
  the system picker.
- Rate: More → Rate Galla opens the store listing; Play's own review sheet
  appears only after 7 days of use and 20 entries, at a happy moment, at
  most every 60 days (brief §12).

## 7. Testing

```sh
flutter analyze
flutter test                      # all tests, about a minute
flutter test test/acceptance      # every screen in en / ur / hi / bn, largest font, small phone; Back from each
```

Set `SWEEP_DUMP=1` to see the full report for any layout problem the
acceptance sweep finds.

Speed checks need a real phone in profile mode (an emulator is not a
low-end phone):

```sh
flutter run --profile --dart-define=GALLA_SEED=5000
```

The first start fills the data (about 10 s, once). Then check the brief
§4.1 targets with DevTools' performance view.

Still to be done by hand on the low-end test phone (brief §14):

- Every §4.1 target, including scrolling the 5,000-entry ledger.
- Camera: open, scan and close 20 times in a row.
- Voice bill: the 15 sentences in a quiet room and a noisy shop, three
  voices; airplane mode with the phone's offline speech pack for the
  language installed.
- Backup → uninstall → reinstall → restore gives identical data.
- Airplane mode: everything except backup works.

## 8. Known points for the client

- Splash and start time. The brief asks for a full Flutter splash for
  about 1 s after the system one, and also Home within 1.5 s from a cold
  start on a mid-range phone. On the M10 emulator, Android takes about
  1.0 s to the first frame and the splash then holds for 900 ms
  (`SplashScreen.duration`), so Home appears at about 2 s. Shortening the
  splash (or ending it as soon as Home is ready) would meet the target.
