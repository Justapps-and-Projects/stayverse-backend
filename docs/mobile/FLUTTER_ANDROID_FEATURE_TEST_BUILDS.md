# Flutter Android feature test builds — 2 December 2026

Sources: `stayverse-user-app-master` and `stayverse-agent-app-master`. Expo is not used for these APKs. Generated testing versions: User 1.0.44+44, Agent 1.0.53+53.

## Implemented

- Both Android login screens: centered, accessible Google buttons, existing StayVerse web OAuth client, native account chooser, cancellation handling and nonblank ID-token exchange at the role-specific backend endpoint. Backend sessions use the existing guarded persistence path; password login remains available. No mock login or credential logging was added.
- Agent apartment creation: one optional MP4/MOV video, real native metadata probe, positive duration up to 42 seconds, maximum 50 MB; add, preview, replace and remove. The selected draft is carried through listing preview into the existing `apartmentVideo` multipart field alongside photos. Playback is disposed/paused on lifecycle/navigation changes. Video editing on already posted listings is not part of this change.
- Agent amenities: Indoor Chef and Elevator, retaining Swimming Pool and existing Lift data. Preview icons are included.

## Google setup

Existing Firebase project:`stayverse-82fdd`. Existing public server/web OAuth client:`576811326554-t11hkabu4d5oog1vf8ce8renubj219qn.apps.googleusercontent.com`. No Firebase project, provider or duplicate OAuth client was created.

Confirm these release fingerprints on the existing Android Firebase apps and matching Google OAuth registrations:

| App/package | SHA-1 | SHA-256 |
| --- | --- | --- |
| User `com.stayversepro.app` | `6E:28:21:00:ED:AB:C1:8A:4D:29:C0:8C:14:FE:B9:A6:E2:B4:8F:ED` | `bfd67ee0cb593ab46bc4c1951d1f3f294bb9845128764989cdc6f1ae3665530d` |
| Agent `com.stayverse.agent.app` | `70:55:1C:42:82:F8:3E:3D:54:65:5E:3F:4B:AE:14:BE:36:21:FA:E7` | `83144922dc6c589d6b72d38b95a5e50d81a1e3f01e64cf6646553483830d1ba6` |

The local Agent google-services file has no OAuth client entries, so the existing web client is explicitly supplied in Dart. User's file includes that web client. Neither local file establishes remote Android certificate registration. Browser control timed out; owner confirmation is pending. A build/test pass does not establish live Google authentication. Google developer error 10 should be investigated against these exact package/certificate registrations. Use existing Firebase Android apps, not duplicate projects.

## Backend and testing limits

Server-side video probing validates duration/media independently of client metadata; its implementation must be deployed on the backend before testing live uploads if not already present. Storage previously returned 503. Existing Google endpoints verify provider tokens; no production user/listing/identity/payment writes were performed by automated tests. Only production is available, so end-to-end authentication and upload remain manual/device/provider gates. No backend deployment or iOS rebuild is performed by this Android testing task.

## Evidence

Final automated checks, signed artifact paths/sizes/checksums and build provenance are appended after the actual builds complete. These are testing candidates, not production-release approval.

## Automated verification results

- User Flutter:11 tests passed. Agent Flutter:16 tests passed. The suites include native-sign-in boundary mocks and synthetic role-specific backend transport contracts, not live Google authentication.
- Both Flutter analyzers:no issues after fixing style lints and regenerating only local Envied client settings. Private generated settings are not committed.
- Backend video:8 tests passed, covering the exact42-second boundary, overlong/invalid durations, disguised audio, unsupported media, size limits, malformed probe data and multiple videos. Clean staged-source backend compilation passed.
- Public live API-schema request timed out at20seconds; deployed video-handler presence was not verified. No production write-flow was tested.
- Source commits:`788b39634` backend video validation/persistence; `f8c7b587e` Flutter Google login, video, amenities and new versions. Unrelated backend approval/provider/admin changes remain outside these commits.

Evidence is in `evidence/flutter-feature-builds/`. Device login, video upload/storage, Play processing and production readiness remain unverified. The owner requested help checking SHA fingerprints; setup steps were provided, and registration confirmation is still pending.

## Final video race fix

Agent1.0.53+53 supersedes the first1.0.52+52 candidate. The form now blocks Next while the gallery selection/native metadata validation is pending, and releases that busy state on cancellation or failure. Native probe cleanup is bounded; preview cleanup/play errors are contained. Two widget tests verify pending-selection, cancellation and failure recovery. Final Agent suite:16 tests PASS; final analyzer:no issues. Source commit:`0f3fb4f0f`.

The tool session restarted and cleared temporary logs. Saved source, earlier test evidence, and Agent52 verification survived in the workspace. The signed User44 output was recovered and independently verified:package/version, ZIP integrity, signature continuity, universal ABIs and16KB alignment PASS. Its compiled payload contains the Google button, the approved backend URL and the existing web OAuth client ID. The final User native-process exit log did not survive, so its absence is recorded rather than represented as retained evidence.

## Final testing artifacts

| App | Version/build | APK | Bytes | SHA-256 |
| --- | --- | --- | --- | --- |
| User | 1.0.44/44 | /Users/admin/Desktop/STAYVERSE/release-artifacts/stayverse-user/android/stayverse-user-flutter-1.0.44-44.apk | 97857205 | dc60b2854679753b0a28a420c7ae287c459ada2be6b931fea795bac8cedfbf88 |
| Agent | 1.0.53/53 | /Users/admin/Desktop/STAYVERSE/release-artifacts/stayverse-agent/android/stayverse-agent-flutter-1.0.53-53.apk | 97566296 | 6d7291a261dba309e7b0c1a60a8a489cc7dcfcffea7441ab6aaa9aaaf806eaa9 |

Both final APKs:ZIP integrity, package/version, release signature continuity against the historical local Flutter APK, universal ABIs and16KB ELF/ZIP alignment PASS. Compiled payload checks confirm Google UI/configuration and, for Agent53, video/amenity strings and the pending-video guard. Narrow bundled client .env checks found no privileged-credential markers; this is not a full security audit.

User native exit log was lost on the tool restart; the recovered signed artifact is independently validated. Agent53 native build exited0; retained build log records1710.7seconds. These host build times are not app runtime-performance measurements. Installation, live Google sign-in, video upload/storage and session persistence on phones remain NOT EXECUTED. No new AAB, iOS IPA, production backend deployment or public app release was performed in this task.

Use Agent53, not the superseded52 candidate linked during progress. Google test accounts must correspond to the intended StayVerse role. Confirm Firebase release fingerprints before testing Google; deploy/review the prepared backend video patch and restore storage health before expecting live upload success.
