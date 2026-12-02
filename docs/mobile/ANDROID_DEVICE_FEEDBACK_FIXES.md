# Android device feedback fixes

Target device reported: Samsung A03s. Android source is Flutter; Expo remains the iOS source. Target testing releases: User 1.0.45 (45), Agent 1.0.54 (54).

## Findings and changes

- Shared screens previously disabled keyboard resizing outside authentication and forced a full-screen body height beneath app bars/navigation. Both Flutter applications now respect the actual scaffold viewport and bottom safe area. Short forms can scroll above the keyboard. The booking date confirmation action is pinned outside its scroll content.
- Agent gallery selections now have app-owned copies, bounded selection/decode dimensions and explicit format/size validation. Preview receives a frozen draft including the photos; posting validates every photo rather than silently omitting missing files. Missing/unsupported images show actionable errors. The exact original device photo failure has not been reproduced on the physical Samsung phone.
- Withdrawal errors were logged without feedback. Both applications now display provider/backend failures, invalidate bank verification when details change, discard stale lookups, prevent simultaneous submissions and close the password sheet before submitting. Password and KYC checks remain enforced. Acceptance means a request was submitted, not that bank settlement completed.
- User wallet refresh previously returned before state synchronization completed. Booking now awaits the current balance, initializes only the shortfall, requires checkout completion and successful server verification, then refreshes balance before booking. Cancellation, failed verification and delayed credit stop the flow without prompting another charge. Other payment consumers also stop after failed verification. Original payment errors are no longer overwritten by a generic retry toast.
- The backend checkout patch removes the mandatory separate customer-creation request and initializes Paystack using email and integer kobo, validating amount precision and the checkout response. It creates a pending ledger record only after initialization. Valid HTTPS callback URLs are included; invalid placeholders are omitted. This matches Paystack's [transaction initialization API](https://paystack.com/docs/api/transaction/). No wallet credit is granted by initialization.

## Validation and limits

Automated checks use synthetic local files and mocked network/payment providers. No real bookings, transfers, registrations or payment charges were performed. Evidence is in `docs/mobile/evidence/device-feedback-fixes/`. APK signature verification does not establish physical-device behavior.

The checkout server patch is now deployed to Render as commit `c7d3d0b2080f7b375ae54365ded32ed2754b0048`. Render Live status, exact source and independent health/listings API checks are recorded in RENDER_CHECKOUT_DEPLOYMENT.md. Live authenticated payment/provider behavior still requires owner device verification; no real transaction was performed by the agent.

Automated results: User Flutter 24 tests passed; Agent Flutter 27 tests passed; both analyzers report no issues. The isolated backend checkout patch builds and passes 13 tests.

## Samsung A03s retest

1. Update both APKs over the existing installation. Open pricing, password, KYC and wallet forms; focus the last field, scroll, and confirm the action remains reachable with the keyboard open.
2. Agent: choose two or more gallery photos, preview, swipe the gallery, go back/edit, preview again and post an authorised test listing. Confirm persisted photos on its detail page. Test cancellation and a missing/unavailable photo.
3. Agent: verify a bank account, change bank/account and confirm a fresh verification is required. Confirm failure messages are visible; do not repeat a withdrawal with an uncertain result before checking transaction history.
4. User: choose dates on the compact screen and confirm the full CTA is visible. Check existing-balance booking and cancelled checkout. After backend deployment, use an authorised payment test to confirm checkout, server verification, wallet refresh and booking in sequence.

Physical device and live financial outcomes remain to be verified by the owner.

## Verified testing APKs

User: `/Users/admin/Desktop/STAYVERSE/release-artifacts/stayverse-user/android/stayverse-user-flutter-1.0.45-45.apk` — 97,939,129 bytes; SHA-256 `e95f06dd72b5b21045dfc09ede67814e619c17f4d1f4476436aa89065635c8f1`. Version/package, signature continuity, ZIP, all three ABIs and 16 KB alignment pass. Compiled feature markers and the new backend URL are present. Installation and live workflows are not executed here. Agent: `/Users/admin/Desktop/STAYVERSE/release-artifacts/stayverse-agent/android/stayverse-agent-flutter-1.0.54-54.apk` — 97,582,676 bytes; SHA-256 `2cdb018846512f65fa4adbf6a30a7f4ddde2bbf63335557f7db7f79d1d1869ff`. Version/package, signing continuity, ZIP, all three ABIs and 16 KB alignment pass. Compiled photo/withdrawal markers and the new backend URL are present. Both native builds exited successfully; the logs are retained.
