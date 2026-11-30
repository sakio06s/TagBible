# Daily Recovery Implementation Plan

> Execute natively with superpowers:executing-plans; independent review before release.

Goal: Correct today's outage and prevent a missed scheduler from blocking current reading.
Architecture: existing immutable schedule plus server on-demand validated sources and bounded client retry.
Spec: ../specs/2026-12-01-daily-recovery-design.md

- [x] Capture failing endpoint tests: missing canonical/today succeeds from official, fallback YouTube, wrong-date rejection, immutable canonical priority, failures no-store, invalid query/method rejection.
- [x] Bundle reproducibly generated pinned CUV corpus, reuse updater parsers in api/daily-live.py with bounded source requests and same JSON shape. Verify corpus against pinned XML and today's importer output.
- [x] Capture browser regression: production static stale + canonical missing + live available yields today; all sources failed retains dated reading, retries on visible missing, no ongoing retry once current, historical dates never read live.
- [x] Add source fallback helper and bounded retry within existing safe reading/draft gates; document limitations and operational checks. Test Python importer suite, API and Chromium/WebKit reading flows.
- [x] Independent review, publish, confirm deployment bytes and actual API/static date. No production DB migration.

Review focus: midnight between source calls, cache TTL not crossing Taipei midnight, canonical failure not overwriting immutable records, malformed source responses, browser historical navigation and active drafts.


## Verification ledger

- Existing unmodified importer successfully resolved Dec 1 and manual workflow_dispatch restored production Dec 1 哥林多後書6:1-13 (run 46529446825). Automatic schedule history had no run after Nov 30 11:46 UTC.
- RED endpoint missing → GREEN official/canonical/YouTube/history/error tests; actual forced-canonical-outage source resolution exactly matched the scheduled importer JSON.
- RED production static/canonical absence never requested live → GREEN Chromium/WebKit recovery, dated fallback, retry stopping, history isolation and persisted annotation identity.
- Independent review found two important boundaries: a request spanning Taipei midnight could cache yesterday for300 seconds (RED→GREEN no-store test); choosing Today disabled retries (RED→GREEN actual focused date-picker test in both engines). Added same protection for ongoing input/modal/selection or in-flight date loading. No deferred findings.
- Python full importer/API suite:37 tests. Existing daily/daily-preview/recent-reading/recent-reading-edges plus scripture API tests cover date races, midnight drafts, invalid/future dates, historical checkin and preview outages.
- Deployment is verified separately after merge; no database migration, secret or paid service setup is required.
