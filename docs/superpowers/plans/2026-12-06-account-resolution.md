# Account Resolution Plan

> Execute natively; independent security/code review before release.

Goal: prove two accounts, keep exactly one unchanged, delete the other with resumable completion.
Spec: ../specs/2026-12-06-account-resolution.md

- [x] Add disposable SQL tests (service-role-only, proof expiry, exact pair/choice, immutable keeper, owner/admin block, changed fingerprint, quarantine, scrub own/public but retain other authors, idempotent stages). Observe failures, add narrow private ticket and cleanup RPC plus write guards.
- [x] Add Node server tests for origin/size/method checks, actual getUser JWT validation, two provider identities, config unavailable, proof hashing, keep-only commit, rejected arbitrary IDs, resumable official admin deletion. Implement api/account-resolution.js and server-only helpers.
- [x] Add secondary OAuth callback page and conflict UI with verification, two summaries, radio choice, deletion consent and resume/rebind. Integrate adapter into account.js without guest import or account cache leakage. Browser tests cover both keep choices, cancel, no secret URL, errors and partial retry.
- [x] Run relevant Google/LINE/cloud/group/privacy regressions, isolated SQL and API suites. Review the whole branch, fix verified important findings. Document exact migration and encrypted Vercel-key setup links, publish UI fail-closed until backend ready.

Review focus: manipulated keeper/discard IDs; account changes between proof/commit; request lost after cleanup or auth deletion; stale JWT writes during quarantine; concurrent source data update; group-owner/admin deletion; identity relink interruption; main/secondary OAuth storage isolation and app-handoff failures.

## Ledger

Plan stage: implementation started. No production data deletion authorized by blanket setup; each future deletion requires the in-app double-account verification, preview choice and explicit destructive confirmation. Publication/config changes retain existing authorization.


## Verified findings / decisions

- API and SQL suites passed, including the actual service-role execution grant. Migration repeats without deleting data. Preview proof checks and actor locks protect content cleanup; auth account deletion only uses official Admin API.
- Independent security review found two P2s: late preview could reopen a canceled chooser; failed keeper loading could show success and later offer guest import. Both were reproduced RED. Generation/account checks now discard late previews; keeper adoption requires ready owned data and preserves import suppression through retry. Browser regressions are GREEN in Chromium/WebKit.
- Default old group fixture used fixed October archive dates with a moving current month; pinning its test clock to Nov19 restores intended one-month navigation. No production behavior changed for this fixture correction.
- Public Vercel environment metadata confirms no server key configured. Production activation needs the additive SQL, server-only encrypted key and redeployment. No real account was deleted during development. Backend remains fail-closed before those steps.

- Concurrent cleanup test proved a stale-JWT write started before retirement waits on the actor lock then rejects, without recreating personal data. Keeper row remains.
- Confirmed opaque sb_secret keys use apikey only, not Bearer authorization; added failing header regression and corrected both privileged RPC/admin requests. Legacy JWT service_role keeps its Bearer header.
- Scrubbed discarded profile/group/fingerprint metadata from all old preview receipts as well as current one; retained audit rows contain no deleted note/message content.
- Activation remains pending user-side SQL installation + Production-only encrypted secret + redeployment. This release does not trigger a real account deletion.
