# Render checkout release — 2 December 2026

Status: LIVE — exact release commit confirmed in the Render dashboard. The owner started deployment through Firefox after the agent browser controls failed. Controls recovered for independent verification: Render shows Deploy succeeded | Live for the approved commit.

- Service: stayverse-backend-v2 (`srv-dbjheds9v7es73a44pgg`)
- URL: https://stayverse-backend-v2.onrender.com
- Dashboard: https://dashboard.render.com/web/srv-dbjheds9v7es73a44pgg/deploys
- Production base confirmed in Render: `fc7e851cbdc44e03cda26930ae01aea60b699f58`
- Release branch: `codex/render-checkout-fix`
- Release commit: `c7d3d0b2080f7b375ae54365ded32ed2754b0048`
- Source: https://github.com/Justapps-and-Projects/stayverse-backend/commit/c7d3d0b2080f7b375ae54365ded32ed2754b0048

## Release contents

Only these files differ from the deployed production base:

1. `stayverse-backend-main/src/modules/payments/service/payments.service.ts`
2. `stayverse-backend-main/src/modules/payments/service/paystack.service.ts`
3. `stayverse-backend-main/src/modules/payments/service/payments-checkout.spec.ts`
4. `stayverse-backend-main/src/modules/payments/service/paystack-checkout.spec.ts`
5. `stayverse-backend-main/package.json` — three Jest import-mapping lines, with no dependency changes.

The two runtime service changes remove the separate customer-creation prerequisite for checkout, validate amount precision and complete checkout responses, and omit invalid callback URL placeholders. Pending transactions are recorded only after successful initialization; initialization does not credit a wallet. Existing database, storage, authentication and other provider code is preserved from the deployed production base.

## Validation

- Nest build passed on the isolated production-based release.
- Both checkout suites passed: 13 tests, using fake providers and synthetic data.
- The first fresh run exposed the production branch's missing Jest `src/...` import mapping. The existing reviewed mapping was then included; the final rerun passed. Both logs are retained.
- Pre-deployment public listings API returned HTTP 200. The first health request timed out while the free service was cold.
- No real charge, withdrawal, booking or production test account was created.

Evidence: `docs/mobile/evidence/render-checkout-deploy/`.

## Deployment and remaining verification

In the signed-in Firefox Render service, choose Manual Deploy → Deploy a specific commit, enter the full release SHA above, and deploy it. Render explicitly supports commits from any branch. Automatic approval review rejected updating the shared production `main` branch because Render deployment authorization did not explicitly authorize changing that branch; no main update was executed. The configured main branch therefore still points to the previous release. Use this exact release commit for redeployments until a separately approved merge includes it in main.

Verified deployment: https://dashboard.render.com/web/srv-dbjheds9v7es73a44pgg/deploys/dep-dc89edijnfac73e7pur0

Render source: `c7d3d0b2080f7b375ae54365ded32ed2754b0048`; status: **Deploy succeeded | Live**; duration: **1m 59s**. Render logs show the service live on 2 December 2026 at 23:11:58 GMT+1. Firebase initialization and Mongoose module initialization were successful in the visible startup logs.

Independent live API verification returned HTTP 200 and application status 200 for `/health` (`status: ok`) and `/apartment?limit=1&page=1` (one apartment, no application error). No listing contents or credentials are recorded in the evidence.

Live authenticated checkout still requires an owner-controlled device test; the agent has not initiated a real payment.

The GitHub PR API returned HTTP 401, so no new focused PR was created. The release branch was successfully published through the existing Git connection. The broader mobile draft PR was not merged.
