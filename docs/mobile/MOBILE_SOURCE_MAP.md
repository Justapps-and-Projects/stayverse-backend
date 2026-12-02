# StayVerse mobile source and artifact map

This is the user's authoritative selection as of 2 December 2026. Do not select a framework based on a newer version number.

| Deliverable | Source | Build entry point |
| --- | --- | --- |
| Android User APK/AAB | `stayverse-user-app-master/` | `bash scripts/build-mobile-releases.sh user android` |
| Android Agent APK/AAB | `stayverse-agent-app-master/` | `bash scripts/build-mobile-releases.sh agent android` |
| iOS User IPA | `stayverse-expo/apps/user-app/` | production EAS iOS build from that directory |
| iOS Agent IPA | `stayverse-expo/apps/agent-app/` | production EAS iOS build from that directory |

## Android feature parity update

Google login, Agent apartment video and the requested amenities are now implemented in the Flutter sources; see `FLUTTER_ANDROID_FEATURE_TEST_BUILDS.md` for this change's checks, artifacts and remaining live-provider gates.

- Both Flutter login screens have active centered Google buttons. Native ID tokens are exchanged at the role-specific backend endpoint, then passed through the existing session validation/persistence path. Cancellation and missing tokens fail safely.
- Agent apartment creation supports one optional MP4/MOV, up to42seconds and50MB, with native duration/size checks, preview, replace/remove and multipart upload. Existing-listing video editing is outside this change.
- Indoor Chef and Elevator are available alongside Swimming Pool and retained Lift data, including preview icons.
- Manual address acceptance, the exact attached splash/loader equivalence and chat visual parity retain the earlier audit's pending runtime/visual checks; these are not silently claimed complete by the new feature tests.
- Live Google OAuth certificate registration and video backend deployment/storage health require confirmation before end-to-end testing can pass. No mock production authentication/upload was added.

## Existing Android candidates

Previous candidates: User Flutter1.0.43+43 and Agent Flutter1.0.51+51. Updated feature test builds are User1.0.44+44 and Agent1.0.53+53, with final status in the feature build report. These were generated from the correct Flutter folders and signed with certificates matching the respective prior Flutter APKs. The previous candidates predate these feature additions and are retained as history. The new feature builds must be used for the requested tests.

Exact paths, sizes and SHA-256 are in `evidence/release-artifacts.json` and the release report. `release-artifacts/reports/ANDROID_RELEASES.md` lists only the selected Flutter outputs. Expo Android binaries remain historical experimental outputs and are not approved Android deliverables. iOS source changes must remain aligned with Android behavior through explicit implementation in each framework.


Device-feedback follow-up: User1.0.45+45 and Agent1.0.54+54 address keyboard sizing, Agent photo preview/post, withdrawal feedback and User booking checkout. See ANDROID_DEVICE_FEEDBACK_FIXES.md for current validation and artifact availability. User44/Agent53 above are historical feature candidates.
