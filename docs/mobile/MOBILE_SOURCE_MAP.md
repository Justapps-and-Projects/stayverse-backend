# StayVerse mobile source and artifact map

This is the user's authoritative selection as of 2 December 2026. Do not select a framework based on a newer version number.

| Deliverable | Source | Build entry point |
| --- | --- | --- |
| Android User APK/AAB | `stayverse-user-app-master/` | `bash scripts/build-mobile-releases.sh user android` |
| Android Agent APK/AAB | `stayverse-agent-app-master/` | `bash scripts/build-mobile-releases.sh agent android` |
| iOS User IPA | `stayverse-expo/apps/user-app/` | production EAS iOS build from that directory |
| iOS Agent IPA | `stayverse-expo/apps/agent-app/` | production EAS iOS build from that directory |

## Android feature parity findings

This inspection does not establish that all earlier requests are implemented in Flutter.

- Google sign-in buttons remain commented out in both Flutter login pages. User has an older Google service; Agent has no corresponding Google sign-in dependency in pubspec. A working Android token/backend exchange and centered accessible buttons still need implementation and real-device verification.
- Agent apartment creation has image picking but no apartment-video field, upload or duration validation. One video with a maximum duration of42seconds remains to be ported and verified end to end.
- Agent amenities currently include Swimming Pool and Lift, but not Indoor Chef or Elevator by those names. Preserve existing saved values while adding the requested choices.
- Agent apartment state/request carries a manual address; transport/backend acceptance and stale place-ID behavior still require targeted checks and live testing in a safe environment.
- Both Flutter apps already have GIF splash/loading components, but equivalence to the newly attached assets has not been verified. Chat layout parity has not been visually validated.
- Startup, endpoint, release-signing, optional-initialization and earlier authentication fixes exist in Flutter and passed the documented automated checks. This does not establish complete login/onboarding/recovery/business functionality.

## Existing Android candidates

User: Flutter1.0.43+43. Agent: Flutter1.0.51+51. These were generated from the correct Flutter folders and signed with certificates matching the respective prior Flutter APKs. They predate completion of the feature gaps above. No unchanged rebuild was performed merely to relabel them.

Exact paths, sizes and SHA-256 are in `evidence/release-artifacts.json` and the release report. `release-artifacts/reports/ANDROID_RELEASES.md` lists only the selected Flutter outputs. Expo Android binaries remain historical experimental outputs and are not approved Android deliverables. iOS source changes must remain aligned with Android behavior through explicit implementation in each framework.
