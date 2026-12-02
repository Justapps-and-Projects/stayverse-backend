# Mobile build guide

## Choose the actual implementation

Do not mix artifacts or signing identities between Flutter and Expo. Legacy `builds/*-latest.apk` are Flutter 1.0.x files; current Expo releases are 2.0.x. Android User is `com.stayversepro.app`, Agent `com.stayverse.agent.app`; iOS User is `com.stayverse.app`, Agent `com.stayverse.agent.app`. User and Agent can coexist because their IDs differ. Expo and Flutter of the same app share an ID, so their signing and upgrade path must be verified. Confirm Play/App Store records against these identifiers before submission. Do not rename an ID to work around an upgrade error.

Current planned Expo release: 2.0.3, Android code 51 for both; iOS Agent 17/User 16. EAS excludes generated native folders and regenerates them from app.config using Expo CNG; keep locally generated native versions aligned when those folders are present. Run `node scripts/check-mobile-release-config.cjs` before upload. Choose the next unused store build number if another release has since been uploaded.

## Tools

- Expo SDK 57/React Native 0.86, Node 22, pnpm 9.15.9. Use the lockfile; avoid blanket upgrades. An existing authenticated Expo account and project access are required.
- Flutter 3.44.2/Dart 3.12.2, as tested locally and pinned in both `.fvmrc` files. CocoaPods 1.16.2. Android JDK 17, SDK/build-tools 36. Existing Flutter Gradle wrappers are 8.13; Agent AGP 8.6.0/Kotlin 2.1.0; User AGP 8.11.1/Kotlin 2.2.20. Gradle future-support warnings are not proof of a current compile failure.
- For iOS use full Xcode 26+ and the applicable iOS SDK, either on an approved Mac or EAS `sdk-57`. Local Command Line Tools alone cannot archive or run an iOS simulator. Verify the actual cloud image, signing and submission processing separately.
- Review Android SDK licenses manually when required. Do not pipe automatic acceptance of legal terms.
- Ensure adequate disk and memory. This host had approximately 5–8 GiB free and a System UI ANR in its Android emulator; full local build plus emulator concurrency is unsuitable here.

## Environment

All mobile production API/socket settings must resolve to `https://stayverse-backend-v2.onrender.com`. Never copy backend MongoDB, JWT signing secrets, Firebase Admin JSON or storage service keys into a client. Mobile Firebase client files are distinct from Firebase Admin credentials.

Expo production profiles in each app's `eas.json` supply `APP_ENV=production`, the correct target and public API/integration settings. Native version/config drift is checked by the preflight script. Missing app integration keys must be repaired, not replaced with mocks. Verify Android Firebase package/SHA certificates and Google iOS client/URL scheme against their registered clients.

Flutter uses Envied for client settings. Production API selection uses the public default in `lib/core/config/evn/env.dart`, optionally overridden by `--dart-define=STAYVERSE_API_BASE_URL=https://approved.example`. Keep both compiled endpoint tests aligned with the approved environment. Generated private configuration is not staged. Edit private `.env` locally for remaining settings, then regenerate only the environment source from the app directory:

```sh
dart run build_runner build --build-filter lib/core/config/evn/env.g.dart --delete-conflicting-outputs
```

Check the resolved endpoint through a test; do not print the whole generated file or private environment. Release must use `mode=prod`. The environment file is bundled by existing Flutter assets; it may contain public client settings only. Never bundle administrative credentials.

## Automated gates

From the repository root:

```sh
node scripts/check-mobile-release-config.cjs
cd stayverse-expo
pnpm install --frozen-lockfile
pnpm --filter @stayverse/agent-app typecheck
pnpm --filter @stayverse/user-app typecheck
pnpm test
```

Independently from each Flutter app:

```sh
flutter doctor -v
flutter pub get --enforce-lockfile
flutter analyze --no-pub
flutter test --no-pub
```

There is no supplied `integration_test` harness covering device workflows. Adding an empty integration folder is not a passing integration suite. See the matrix for actual executed and blocked tests. `.github/workflows/mobile-stabilisation.yml` adds Linux static/unit gates; it does not claim signing or device validation and does not introduce paid macOS infrastructure.

## Android builds

Preserve the existing production/upload signing keys. Keep `android/key.properties` and keystores out of Git. Flutter release no longer falls back to the debug key. EAS must inject the already-approved remote credentials; a native Gradle template's debug key is unsuitable for local distribution. Do not generate replacement keys silently.

Expo, independently from each app directory:

```sh
npm exec --yes --package=eas-cli@27.5.0 -- eas build --platform android --profile production-apk
npm exec --yes --package=eas-cli@27.5.0 -- eas build --platform android --profile production
```

Flutter, from the repository root:

```sh
bash scripts/build-mobile-releases.sh user android
bash scripts/build-mobile-releases.sh agent android
```

The script makes a universal release APK and release AAB, copies them to `release-artifacts/stayverse-{user,agent}/android/` and records source state/checksums. It does not auto-install or publish. A dirty-tree build must retain its exact source snapshot; a commit hash alone is insufficient provenance.

Verify a resulting APK using the approved signing certificate SHA-256 and upgrade floor:

```sh
python3 scripts/verify-mobile-apk.py /absolute/path/app.apk \
  --build-tools /absolute/path/android/sdk/build-tools/36.0.0 \
  --package APPROVED_PACKAGE \
  --certificate-sha256 APPROVED_CERTIFICATE_DIGEST \
  --min-version-code 51 \
  --report /absolute/path/apk-verification.json
```

This validates ZIP/signature/package/version, universal ABIs, absence of debug identity, 16 KB ELF/ZIP alignment, size and SHA-256. It explicitly leaves installation/startup/functionality unexecuted. For AAB, verify JAR signing, bundle metadata and final split APKs through Play internal testing/bundletool. AAB cannot be installed directly like an APK.

On an authorised test device:

```sh
adb devices -l
adb -s DEVICE install /absolute/path/app.apk
adb -s DEVICE shell am start -W -n APPROVED_PACKAGE/.MainActivity
adb -s DEVICE logcat -d -s AndroidRuntime:E flutter:E
```

First test clean install on a disposable device/profile. Then install the previous approved compatible build and `adb install -r` the new one. A different certificate means incompatible update; a lower code means version downgrade. Do not uninstall production apps or delete user data to disguise these failures. `-d` is not an upgrade fix. Capture screens and exercise every mandatory matrix scenario. Use ARM64 physical hardware and supported OS/screen variants, including a 16 KB environment. Do not replace these tests with x86 emulator results.

## iOS builds and TestFlight

Expo from each app directory:

```sh
eas build --platform ios --profile production
```

Flutter on a suitable Mac:

```sh
bash scripts/build-mobile-releases.sh user ios
bash scripts/build-mobile-releases.sh agent ios
```

Apple Developer account was confirmed as Lawrenceobazee@gmail.com in prior work. If its session expires, the owner must complete authentication/2FA. Keep Sign in with Apple and production APNs push entitlements enabled. The inspected User 15 candidate lacks APNs and is superseded; regenerate profiles after owner 2FA before building User 16/Agent 17. Regenerate a profile only if it is missing required entitlements; do not revoke certificates indiscriminately. Inspect final profile expiry/team/bundle ID, distribution certificate, Apple sign-in and push entitlements. App Store IPAs do not install by arbitrary sideload; use TestFlight after App Store Connect processing. Simulator archives are separate artifacts and cannot be used as distribution IPAs.

Where App Store Connect access is available, upload to the matching app record with EAS Submit/Transporter, validate processing, install via TestFlight and exercise device workflows. Upload and processing are not physical-device validation. Public App Store submission requires separate explicit approval and is not part of an automatic build script.

## Release decision

Use `MOBILE_TEST_MATRIX.md` and `MOBILE_RELEASE_READINESS_REPORT.md`. Block release on failed/untested mandatory auth, signing, installation or critical business gates. Payment/email/Dojah remain external configuration dependencies; do not show successful booking/verification for unimplemented or failed operations. Never rename an old/debug/unsigned artifact to imply a new production release.
