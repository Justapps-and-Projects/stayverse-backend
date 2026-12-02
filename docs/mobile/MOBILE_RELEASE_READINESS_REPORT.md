# Mobile release readiness report — 2 December 2026

## Authoritative platform sources — user correction, 2 December 2026

- Android User APK/AAB: `stayverse-user-app-master/` (Flutter).
- Android Agent APK/AAB: `stayverse-agent-app-master/` (Flutter).
- iOS User/Agent IPA: `stayverse-expo/apps/user-app/` and `stayverse-expo/apps/agent-app/` (Expo).

All Android feature work must land in the Flutter folders. Changes in Expo do not automatically reach Flutter. Expo Android artifacts are retained as historical experimental evidence and are excluded from the selected Android release. Earlier references to Flutter as legacy or Expo as the primary Android release are superseded by this explicit selection. Android feature parity is incomplete; see `MOBILE_SOURCE_MAP.md`. Existing APKs must not be described as containing every requested update.

## A. Root causes and limits

**All four selected mobile variants remain BLOCKED for public release.** Automated checks and signed Android candidates are available; successful installation, authentication and business workflows on supported devices have not been established. No public release, production merge or backend deployment was performed.

The user identified both/unsure for Expo versus Flutter. The final source selection is Flutter for Android and Expo for iOS. Earlier Expo Android artifacts are historical experimental outputs; their signing mismatch does not block the selected Flutter Android upgrade path.

| Variant | Confirmed finding | What remains unproven |
| --- | --- | --- |
| User Android | Legacy production API selected the old Render service; Flutter startup awaited backend retries. Earlier Expo code 10 was below legacy code 42. New Expo User certificate differs from the legacy APK certificate, preventing direct APK updates. | Exact error on the user's device; clean installation and current runtime crash cause. Do not infer these from compilation. |
| Agent Android | Flutter startup awaited backend retries; earlier Expo code 9 was below legacy code 48. New Expo Agent APK uses a different certificate from the legacy APK, blocking direct legacy updates. Historical APK integrity/signatures passed. | Current device install/launch cause. Emulator package-service failures occurred alongside a System UI ANR and are not proof of an app crash. |
| User iOS | Inspected 2.0.3/15 profile/native configuration lacks APNs entitlement. Former development account literals remain in that superseded binary, now quarantined. | No physical-device crash trace or corrected TestFlight installation. The signed App Store IPA is not an arbitrary sideload package. |
| Agent iOS | Earlier cloud signing failed because its profile lacked Sign in with Apple; a later candidate compiled. Shared push configuration also needed correction. | Do not reuse the historical signing error as proof of the latest runtime cause. New User 16/Agent 17 profiles/builds need owner verification. |

Shared Expo configuration also allowed undefined environment values to erase defaults. Flutter optional Firebase/display initialization could prevent startup after an exception. These source defects were corrected. Exact prior failures cannot all be explained without the missing device logs.

## B. Implemented fixes

- Removed backend warm-up from the Flutter critical startup path; bounded optional native initialization. Updated User's public API default to the replacement Render service and added compiled endpoint checks.
- Corrected Expo environment merging and rejected unsafe production endpoints. Removed request-body logging, release-guarded development login and cleared embedded development form defaults.
- Preserved earlier mobile authentication, manual address, apartment video/amenity, branding and chat changes in a focused mobile source checkpoint. This carries existing work forward; it is not proof those flows passed live device tests.
- Raised Expo Android code to51, version 2.0.3; corrected native-generation packaging so EAS regenerates from app config. Added production push entitlement while preserving Apple Sign-In. Planned corrected iOS builds: User 16/Agent 17.
- Removed Flutter release fallback to debug signing, aligned User MainActivity package, patched JOSE 0.3.4→0.3.5+2 and pinned the tested Flutter 3.44.2 SDK. Reduced Gradle heaps/workers and serialized native builds after host memory exhaustion.
- Added release build/configuration/APK verification scripts, Linux CI gates and a 189-entry route/screen inventory. Original legacy live-login test timed out before its embedded fixture was discovered; replacement tests use synthetic transport and subsequent production checks are read-only.
- Backend selfie verification now requires an explicit true match and valid identity/name data, returning schema-compatible fields. OTP delivery now fails closed without releasing a code when delivery is unconfirmed; cryptographic OTP generation and seven regression cases cover the compatibility contract. These backend changes are not deployed.

Key files: `stayverse-{user,agent}-app-master/lib/main.dart`, their `lib/core` startup/configuration helpers and Android signing files; `stayverse-expo/packages/core/src/config/env.ts`, API/auth helpers, both app configurations/EAS profiles, `.easignore`; `scripts/check-mobile-release-config.cjs`, `scripts/verify-mobile-apk.py`, `scripts/build-mobile-releases.sh`; backend `nin-verification.ts`, `dojah.service.ts`, `otp.service.ts`, UserService and associated tests. The exact committed paths are listed in `CHANGED_FILES.txt`; review the branch diff for full changes. Private environment/generated files and unrelated admin/website/backend work remain uncommitted.

## C. Readiness matrix

PASS applies only to the named gate. Mocked tests do not establish device authentication.

| Gate | Flutter User Android | Flutter Agent Android | Expo User iOS | Expo Agent iOS |
| --- | --- | --- | --- | --- |
| Static/unit checks | PASS, Dart | PASS, Dart | PASS, JS only | PASS, JS only |
| Current compilation | APK and AAB PASS | APK and AAB PASS | Corrected build BLOCKED | Corrected build BLOCKED |
| Release signing | PASS; matches historical Flutter certificate | PASS; matches historical Flutter certificate | Superseded IPA valid signature, incomplete entitlements | Corrected profile not validated |
| Installation | NOT EXECUTED on current candidate | NOT EXECUTED | BLOCKED: owner/device/TestFlight | BLOCKED: owner/device/TestFlight |
| Startup | NOT EXECUTED on current candidate | NOT EXECUTED | NOT EXECUTED | NOT EXECUTED |
| Registration/login/recovery | BLOCKED | BLOCKED | BLOCKED | BLOCKED |
| Session persistence | NOT EXECUTED | NOT EXECUTED | NOT EXECUTED | NOT EXECUTED |
| Backend | Read-only health/catalog PASS; storage 503 | Same | Same | Same |
| Core workflows | NOT EXECUTED on devices | NOT EXECUTED | NOT EXECUTED | NOT EXECUTED |
| Performance | NOT MEASURED | NOT MEASURED | NOT MEASURED | NOT MEASURED |
| Security | Partial static/structural checks; feature gaps remain | Partial static/structural checks; feature gaps remain | Superseded binary quarantined | Corrected candidate absent |
| Distribution | BLOCKED | BLOCKED | BLOCKED | BLOCKED |
| Final | **BLOCKED** | **BLOCKED** | **BLOCKED** | **BLOCKED** |

Selected Flutter Android User/Agent: analysis, unit checks and signed universal APK/AAB compilation PASS. Certificates match each historical APK. Current installations, upgrades, launch and business flows remain unexecuted. Flutter iOS is not a selected release target. Both selected Android apps remain BLOCKED for public release pending feature parity and device verification.

## D. Artifacts

All paths below are relative to `/Users/admin/Desktop/STAYVERSE/`. These are validation candidates, not production-approved downloads. Full metadata and checksums are also in `release-artifacts/reports/artifacts.json`, `release-artifacts/reports/checksums.sha256` and `evidence/release-artifacts.json`.

| Artifact path | Version/build | Bytes | SHA-256 |
| --- | --- | --- | --- |
| `release-artifacts/stayverse-agent/android/stayverse-agent-expo-2.0.3-51.aab` | 2.0.3/51 | 110,996,470 | `5063476a0095abd503b8696f840941f3cf165fadb3ae9855dee7231ec2c3a3f0` |
| `release-artifacts/stayverse-agent/android/stayverse-agent-expo-2.0.3-51.apk` | 2.0.3/51 | 169,059,912 | `ef410f88cf6a254d43d8a04fd42a8aac7fefb0990cd445d770c32ab7c8d03512` |
| `release-artifacts/stayverse-agent/android/stayverse-agent-flutter-1.0.51-51.aab` | 1.0.51/51 | 92,603,641 | `050a8870ba9c1a8b39d495dfc0a21f5f04f8c914c36c8fc03434b64d92d138c0` |
| `release-artifacts/stayverse-agent/android/stayverse-agent-flutter-1.0.51-51.apk` | 1.0.51/51 | 97,251,339 | `6c57ca18b1decabfe917e070d30c246f0ccf4a427cee54b5e7a3d919b0ddb3c8` |
| `release-artifacts/stayverse-user/android/stayverse-user-expo-2.0.3-51.aab` | 2.0.3/51 | 110,157,962 | `6598d80986cecf3c87fa7c3e395a0b8bfff1096dfedf7680a2508b09798a828e` |
| `release-artifacts/stayverse-user/android/stayverse-user-expo-2.0.3-51.apk` | 2.0.3/51 | 168,080,814 | `3b7a6ed61996a1df6a9c5d97b897b699730f89e7a6266bcc017f0127d0dd1422` |
| `release-artifacts/stayverse-user/android/stayverse-user-flutter-1.0.43-43.aab` | 1.0.43/43 | 93,728,226 | `0e57c4c0efa99845fca3767bfda4fffce997e7f8cc2a5ad70f861213b1bf8cc6` |
| `release-artifacts/stayverse-user/android/stayverse-user-flutter-1.0.43-43.apk` | 1.0.43/43 | 97,824,441 | `ba6a0834e692832b604ac08eefbbdd7f68b7be1d2879a29d644269af19b612bd` |

Flutter APK checks include ZIP, package, version, signature continuity, universal ABIs and 16 KB ELF/ZIP alignment. AAB checks include ZIP/JAR signing and matching companion certificate; bundle manifests are not independently decoded and Play processing is unexecuted. Both Expo APKs pass signature/integrity/ABIs/alignment checks, but their composite continuity gates fail against the respective legacy certificates. Both Expo AABs pass ZIP/JAR-signature checks and match their companion Expo APK certificates. Do not change keys or uninstall production user data to conceal incompatibility.

All four requested Expo Android jobs are FINISHED; their IDs, versions and actual build Git metadata are recorded in `evidence/release-artifacts.json`. Downloads and structural verification completed. Signed URLs and credentials are excluded from this report.

Superseded User iOS2.0.3/15:46,199,229bytes, SHA256 `f1bb8bd057150bb61047abdb8562554cb32c6c66a03080742edf612afbf82533`, stored under protected `artifacts/quarantine/`. Signature/ZIP passed, correct bundle/team, profile expiry2027-07-20, Apple Sign-In present, APNs absent. Exact former development literals were detected. **Do not distribute.** Agent2.0.3/16 is superseded, not downloaded/scanned here. Corrected User 16/Agent 17 IPAs are absent; neither is claimed successful.

## E. Executed evidence

- Expo core 111 tests/35 files; UI 11 tests/4 suites; Agent 9 tests/2 suites; User 3 tests/1 suite:PASS. Both app TypeScript checks and three Agent Firebase configuration Node tests:PASS.
- Flutter User 6 tests and Agent 5 tests:PASS; both analyzers:no issues. Separate public-endpoint reruns passed. Test repetitions are not additional independent coverage.
- Backend 26 tests/3 suites:PASS; compilation also PASS using a clean committed-source export plus the final OTP patch. Existing working-tree backend build had passed before this clean-source check. CI has not yet been represented as green.
- Historical Android14/API34 Pixel_8 x86_64 emulator,1080×2400: User42 install returned Success. Activity manager returned ok with23,532ms wait, but System UI ANR and no persistent app process prevented usable launch. This is not a startup benchmark or app launch PASS. Agent installation failed/stalled under that host failure. Screenshot:`evidence/emulator-system-ui-anr.png`.
- Read-only production API health200(1.97s), public apartment envelope200(1.03s), storage health503. Earlier request timed out. MongoDB read-only pingPASS; API timeout prevented database/API parity comparison. No parity conclusion or provider upload test is claimed.
- Host: Intel macOS15.1.1,8GBRAM, Flutter 3.44.2/Dart3.12.2, Node25.8.2 locally; CI configured for Node22. Full Xcode/iOS simulator and physical devices unavailable. No cold/warm-start, scrolling, battery or memory target certified.

Logs, sanitized metadata, config results and screenshot are under `docs/mobile/evidence/`. Only production was available, so no registration/reset-email, booking/payment, KYC, message, upload or deletion workflow was exercised live. The original credential-bearing baseline login attempt timed out; no successful authentication is claimed. Static literal scans are narrow checks, not a penetration test.

## F. Remaining blockers and precise next actions

1. **Apple owner authentication:** complete Apple 2FA personally in the signing terminal for the confirmed owner account. If expired, reopen EAS credentials. Preserve existing certificates/Apple Sign-In, enable push on the existing App IDs and regenerate only incomplete profiles. Build User 16/Agent 17, inspect final entitlements, then upload to matching App Store Connect records, wait for processing and test TestFlight installs. Local Flutter archives require full Xcode 26+/supported macOS.
2. **Android source and feature parity:** complete the missing Flutter features in the two selected folders before another release build; see MOBILE_SOURCE_MAP.md. Both Flutter candidate certificates match their historical APKs. Confirm official Play identities and test previous→new installs without deleting production data. Expo Android artifacts are excluded from this release; their certificate mismatch is historical evidence only.
3. **Devices:** use a supported ARM64 Android phone and iPhone/TestFlight tester, plus reliable emulator coverage. Record clean/upgrade/coexistence installs, visible startup and process survival, crash logs and every mandatory matrix scenario. The unstable host emulator is insufficient evidence.
4. **Test environment:** only production is available. Establish an isolated backend/database and authorised test inbox before write-flow QA. Do not use fake production accounts or real payment/identity transactions as substitutes.
5. **Providers:** repair storage 503 securely in Render and verify controlled upload/read/delete. Restore deferred email, Paystack and Dojah with sandbox tests. Validate modern Dojah firstname/surname/masked-NIN versus the consumer's legacy response contract before enabling KYC; never relax identity checks speculatively. Existing backend provider fallback/logging paths outside this focused patch need security review before deployment.
6. **Provenance/security:** candidates were built from dirty source trees. Source is checkpointed on this branch, but no artifact is falsely attributed to the final clean commit. Require a clean reproducible build and full dependency/security review before production. Owner should rotate previously embedded development credentials if still valid.

## G. Git and CI

Branch:`fix/mobile-stabilisation-release-readiness`, based on`58370f513`.

Source commits: `de6853530` startup/release guards; `af72aa274` versions/CNG; `953603844` embedded defaults/push; `1fcfe5546` activity alignment; `a3c3d9236` selfie gate/resource limits; `8af10b405` prior tested mobile source/branding snapshot; `e919629fc` OTP delivery safeguard. Documentation/CI handoff is a separate commit.

Branch push succeeded. Draft [PR #1](https://github.com/Justapps-and-Projects/stayverse-backend/pull/1) is open. Source/documentation checkpoint `e8eb9a978` was pushed; final artifact evidence is committed separately. GitHub Actions is enabled, but no branch checks or workflow runs were reported when queried: remote CI is NOT EXECUTED/unconfirmed, not green. The GitHub connector returned403 for PR creation; the existing authenticated GitHub CLI successfully created the draft. No repository settings were changed. The workflow adds Linux static/unit/build gates, no store credentials, macOS spending or deployment. Existing unrelated dirty work remains preserved. No merge, force push, store submission or backend deployment is authorised by this report.

## H. Release decision

**Flutter User Android: BLOCKED. Flutter Agent Android: BLOCKED. Expo User iOS: BLOCKED. Expo Agent iOS: BLOCKED.** Mandatory installation/authentication/business/device gates remain untested, provider health is incomplete and iOS owner signing is pending. Android candidates may be inspected in a controlled validation environment after checking their intended signing path; that does not satisfy product readiness. No app is READY FOR RELEASE.

## Subsequent Flutter feature implementation

Google login, Agent apartment video and Indoor Chef/Elevator are implemented in the selected Android source folders. The new feature-testing versions are User1.0.44+44 and Agent1.0.53+53. See FLUTTER_ANDROID_FEATURE_TEST_BUILDS.md for final build artifacts and checks; older artifact tables above remain historical evidence. End-to-end provider/device gates are not implied passed by this update.


## Samsung A03s feedback follow-up

User1.0.45+45 / Agent1.0.54+54 are the new Android testing targets. See ANDROID_DEVICE_FEEDBACK_FIXES.md for the fixes, current build status and retest checklist. User 24 and Agent 27 tests and both analyzers pass; the isolated backend checkout patch builds and passes 13 tests. Live checkout requires server deployment. No physical-device or financial execution is inferred from these checks.


## Checkout backend deployment verified

The isolated production-based checkout patch is Live on Render at commit `c7d3d0b2080f7b375ae54365ded32ed2754b0048`. Both health and the database-backed apartment listing read return HTTP/application status 200. The 13 checkout tests pass. No live payment was made. Main remains unchanged; future redeployments must select this exact release until it is separately approved for main. See RENDER_CHECKOUT_DEPLOYMENT.md.
