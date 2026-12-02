# Mobile stabilisation audit — 1 December 2026

## Authoritative platform sources — user correction, 2 December 2026

- Android User APK/AAB: `stayverse-user-app-master/` (Flutter).
- Android Agent APK/AAB: `stayverse-agent-app-master/` (Flutter).
- iOS User/Agent IPA: `stayverse-expo/apps/user-app/` and `stayverse-expo/apps/agent-app/` (Expo).

All Android feature work must land in the Flutter folders. Changes in Expo do not automatically reach Flutter. Expo Android artifacts are retained as historical experimental evidence and are excluded from the selected Android release. Earlier references to Flutter as legacy or Expo as the primary Android release are superseded by this explicit selection. Android feature parity is incomplete; see `MOBILE_SOURCE_MAP.md`. Existing APKs must not be described as containing every requested update.

## Scope and source state

Branch: `fix/mobile-stabilisation-release-readiness`, created from `58370f513`. The repository already contained extensive tracked and untracked edits across mobile, backend, admin and website code. Existing work was preserved. No database writes, financial transactions, credential rotation, backend deployment or public app publication were performed during this exercise.

There are **two independent implementations** of each app. The user selected both/unsure when asked which builds fail. A supplied failure device, exact installation message or current-device crash trace was not available. Therefore a source finding is not automatically a reproduced cause of every reported failure.

| Implementation | User | Agent | Toolchain |
| --- | --- | --- | --- |
| Current Expo | `stayverse-expo/apps/user-app` | `stayverse-expo/apps/agent-app` | Expo 57, React Native 0.86, React 19, TypeScript, pnpm 9.15.9, EAS |
| Legacy Flutter | `stayverse-user-app-master` | `stayverse-agent-app-master` | Installed Flutter 3.44.2, Dart 3.12.2; repository previously pinned Flutter 3.32.7 |

Expo shares `packages/core` (API, state, auth, storage, sockets), `packages/ui` (brand/components) and `packages/assets`. Flutter has separate Dart source trees, Dio, Riverpod, GetIt, Envied, Firebase and Stream SDKs. Flutter's older `ios-appstore-handoff` is a copied handoff, not the active source; it was not silently rewritten.

The backend is NestJS 11/TypeScript, MongoDB/Mongoose, JWT, Firebase Admin, Stream Chat, Supabase S3 storage, mail, Paystack and Dojah. Website/admin have separate clients; no API contract was changed in this exercise. The replacement API is `https://stayverse-backend-v2.onrender.com`. Payment, email delivery and Dojah were previously deferred and remain unverified release gates. The backend has no implemented refresh-token endpoint; clients must expire sessions rather than fake renewal.

## Confirmed findings and fixes

1. **Flutter User used the obsolete Render URL** in its environment configuration. Agent and current Expo profiles used the replacement URL. User environment was corrected and its generated Envied source regenerated locally. Generated files are not staged: production API selection now uses a public source-controlled default with a `STAYVERSE_API_BASE_URL` build override, avoiding publication of generated settings. This is a confirmed environment divergence; live registration success is not implied.
2. **Flutter first-frame dependency on backend warm-up:** both boot loaders awaited up to three attempts across two paths with 60-second connection and 120-second receive timeouts, before `runApp`. Warm-up now runs without blocking the UI. The existing background routine still catches its network failures. This fixes the dependency, not measured startup speed.
3. **Optional Flutter native services could stop startup:** Firebase initialization had no timeout and refresh-rate plugin exceptions propagated. Added `optional_startup.dart` with bounded execution; Firebase and display-mode initialization use it. Local storage/device-info startup remains essential and needs device validation.
4. **Expo default configuration could be erased by undefined process values:** `getEnv()` spread absent variables over defaults. Defined-value merging now preserves defaults. Production API/socket settings reject cleartext, loopback/private development URLs and embedded URL credentials. Config parsing errors are caught by release preflight rather than hidden behind a fake API.
5. **Android upgrade version mismatch:** known Flutter APKs use User 42 and Agent 48 while recent Expo APKs used User 10 and Agent 9 for the same package identifiers. Android treats such an upgrade as a downgrade if signing matches; a different certificate is a separate incompatible-update blocker. New planned Expo version is 2.0.3, code 51 for both; iOS User 15 and Agent 16. Expo configuration, Android native files, Xcode project versions and Info.plists are aligned. Existing certificates were not replaced.
6. **Flutter release debug-signing fallback:** release build configuration used debug signing when `key.properties` was missing. Removed that fallback; missing release identity now fails rather than creating an incorrectly signed release. Expo native Gradle templates also contain debug signing; EAS credential injection and final APK certificate checks are mandatory. No claim is made that a locally assembled Expo release is production-signed.
7. **Misleading legacy release script:** the old script built debug APKs, tolerated CocoaPods errors and tried unsigned iOS fallback. It now builds release-only universal APK/AAB or signed IPA, fails on required checks, uses repository-relative paths and records checksums/source state. It never labels compilation as device validation.
8. **Sensitive API logging:** Expo request and response bodies could include passwords, tokens or identity data even in development logs and Sentry breadcrumbs. Body logging was removed. Metadata remains. The exported development login helper now refuses release execution.
9. **Hardcoded real-account test:** a User Flutter test attempted a live login using source-embedded account credentials and failed after its 30-second test timeout. Replaced with synthetic transport-contract tests; no credentials are stored in the replacement. Existing credential exposure should be reviewed by the account owner. No password was changed by this exercise.
10. **Dependency advisory:** both Flutter locks contained `jose` 0.3.4, covered by GHSA-vm9r-h74p-hg97. Targeted `flutter pub upgrade jose` resolves 0.3.5+2; no blanket package upgrades. App-level exploitability was not established. Flutter pins now match the installed/tested 3.44.2 toolchain rather than an untested older SDK.
11. **Static-analysis findings:** removed redundant imports/unused route constant, used super parameters, and renamed an unused malformed response filename to conventional casing. No business feature was removed.
12. **Secret/artifact hygiene:** added ignore patterns for local envs, signing files, dependency caches and release outputs. Already-tracked files require separate review; `.gitignore` does not erase history or untrack existing credentials.

## Historical builds versus current failures

Known local `builds/*-latest.apk` and root `artifacts/stayverse-*.apk` are the same September Flutter APKs, not the later Expo artifacts. ZIP integrity passed; both are universal and use distinct IDs. Their certificate digests and checksums are in `evidence/*-historical-apk.json`. They are historical, not corrected releases.

EAS read-only history fetched on 1 December shows latest Agent iOS 2.0.2/15 and User iOS 2.0.2/14 are FINISHED. Recent Expo Android 2.0.2 APKs (Agent 9/User 10) are also FINISHED. FINISHED does not prove installation or launch. The earlier Agent iOS build `4b697d75-6c07-438d-958f-7a37ab72cb00` failed with missing Sign in with Apple entitlement in its provisioning profile; later FINISHED builds demonstrate that the historical compile blocker was overcome. Do not attribute new device failures to that old profile without a current trace.

Latest cloud builds: Agent iOS `e5101101-916d-40bb-83ae-3bc6a0ccfc43`; User iOS `c58a6219-584a-4fa6-9491-06a5cd657321`; Agent APK `d7ee9bfa-c24f-46f1-a4bb-5e0ed26bbd37`; User APK `fc9f83dc-1854-4df5-b11b-3afda4143f18`. Artifact download attempted for Agent but failed at the network layer; no validated download is claimed.

## Environment and external blockers

- Host macOS 15.1.1 Intel. Only Command Line Tools selected, no full Xcode or iOS simulator. CocoaPods 1.16.2. Local archive/signing/TestFlight/device execution blocked. Current Apple requirements require Xcode 26/iOS 26 SDK; use EAS `sdk-57` or an approved macOS build runner and inspect its actual build image.
- Android SDK 36, JDK 17.0.18, emulator 36.4.10. Some SDK licenses are not accepted; the user must review/accept applicable terms. No physical device attached.
- Existing Pixel_8 AVD runs Android 14/API 34 x86_64, 1080×2400. User APK install returned Success and `am start -W` returned status ok/WaitTime 23532 ms, but a screenshot later showed **System UI isn't responding** and neither app process existed. That time is activity-manager wait on a stalled emulator, not a cold-start measurement. Agent install failed with package-service broken pipe and a retry stalled. Emulator was shut down without saving state. Startup and upgrade are not passed.
- Free disk was approximately 5–8 GiB during work. Emulator/build contention was observed; do not treat this host as a representative performance device.
- Backend health initially timed out and storage returned HTTP 503; a later `/health` returned 200. This demonstrates intermittent reachability, not proven registration, database writes, mail, payments, chat or storage round trips.
- No authorised isolated test backend/accounts or verified email delivery was supplied. No real account registration, reset email, identity check, upload/payment or destructive deletion test was performed.

## Files changed and residual risks

Changes are scoped to shared Expo env/auth/API logging, mobile versions, Flutter startup/signing/dependency lock/analysis cleanup, tests, release verification scripts and requested documentation. Full per-file inventory is in Git diff and the release report. Existing unrelated admin/backend/website work remains untouched.

Still required: reliable backend/integration access, identity/payment/email configuration, signing continuity against installed/store certificates, physical-device tests, iOS toolchain/signing access, full business regression, offline UI inspection, secure legacy token-storage migration review, runtime permission/deep-link/push checks, and release-mode profiling. No critical-flow release approval is inferred from mocked tests.

References: [Apple submission toolchain requirements](https://developer.apple.com/support/upcoming-requirements/), [Android 16 KB compatibility](https://developer.android.com/guide/practices/page-sizes), [jose advisory](https://github.com/advisories/GHSA-vm9r-h74p-hg97), [Expo SDK 57](https://docs.expo.dev/versions/v57.0.0/).

## Additional release inspection findings

- Downloaded Expo User 2.0.3/15 candidate (build `06d5ad4e-8d3d-47ad-96f8-bbebb4aa17f9`) passed ZIP and normal macOS code-signature verification. Its decoded App Store profile has the correct bundle/team and Apple Sign-In but **no APNs entitlement**. Both source configs and generated native entitlements lacked `aps-environment`. Added production APNs entitlement to source; new planned iOS builds are User 16/Agent 17. Profile repair requires Apple owner 2FA in terminal session 15481. The signed User 15 IPA is superseded and is not a notification-complete release.
- Shared Expo and legacy User Flutter development form constants carried account-value defaults. Cleared both rather than relying only on debug UI guards. Owner should rotate any still-valid credentials previously embedded in source. The original legacy User test attempted a live login and timed out before its credential-bearing fixture was discovered. It was replaced with a synthetic transport test; subsequent production checks were read-only. No successful authentication is claimed.
- Generated Expo native folders are ignored by Git but were included by the custom EAS ignore file. EAS now excludes them and regenerates native settings from the committed app config. This prevents stale native overrides and makes source checkouts reproducible without publishing local generated files. APK profiles explicitly select the production EAS environment.
- Read-only database/API parity attempt was made using secure local Mongo configuration, but the API request timed out before comparison completed. It performed zero mutations and does not prove or disprove database parity; see `evidence/database-read-only-parity.json`.
- Generated Envied files were intentionally not staged after automatic approval review flagged their possible secret-bearing content. Public API defaults now reside in `env.dart`; local generated configuration and private environments remain outside the commits.

Push entitlement references: [React Native Firebase messaging](https://rnfirebase.io/messaging/usage), [Expo iOS capability synchronisation](https://docs.expo.dev/build-reference/ios-capabilities/).

## Final clean-source review — 2 December

A clean export exposed a missing OTP email-delivery contract dependency. OtpService now accepts the established boolean mailer and explicit transport results, returns delivery status, and fails closed without releasing an OTP on failed/unconfirmed delivery. Cryptographic random generation replaces Math.random. Seven synthetic regression cases cover delivered, skipped, failed and exception responses. This source fix is not a production deployment. Email, Paystack and Dojah remain deferred; the modern Dojah response field/masked-NIN contract still requires provider validation before enabling KYC. Existing unrelated mail transport changes remain outside this branch.

Expo User Android 2.0.3/51 is correctly signed but its certificate differs from the historical Flutter package. Direct APK upgrade is incompatible. Store upload versus app signing identities must be checked without replacing either key or deleting installed user data. Flutter signed APK/AAB builds completed for User 1.0.43/43 and Agent 1.0.51/51; signatures match their respective historical APKs. Compilation and structural checks do not establish functional readiness.

All four Expo Android jobs finished and were downloaded: User/Agent2.0.3/51 APK and AAB. Agent also has a different certificate from its historical Flutter APK. Both APK cryptographic/integrity/alignment checks PASS; direct legacy-update continuity FAILS for both. Both AAB signatures match their corresponding Expo APKs. No install or Play-processing pass is inferred.
