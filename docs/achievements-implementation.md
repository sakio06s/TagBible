# TagBible achievements v0.20

Source: uploaded 獎勵與成就系統.docx. Existing independent Google/LINE login and all records remain intact.

Decisions: one additional main page named 任務成就; retain navigation styling, add one item. Static halos including popup previews. Private restart badge is self-only. Weekly group badges use 1/3/5/10/20/30/52 finalized successful weeks, distinct from personal participation badges at the same thresholds. No fabricated historical weekly targets. Grace uses today/yesterday/day-before-yesterday (Taipei), not 72 rolling hours.

Implementation steps:
1. Shared configuration, date/halo domain rules and distinct lightweight SVG badges.
2. Additive private achievement schema, secure self/peer/group RPC, idempotent derived records and events, target snapshots and delayed weekly settlement.
3. Hooks on original cloud snapshots, completions and interactions; no replacement of original checkin storage. Preserve historical group contributions after members leave.
4. Shared avatar decoration, one page, collection dialogs, grouped deferred unlock prompts and independently synchronized unread/popup state.
5. Isolated SQL permission/date/migration/concurrency tests and mobile Chromium/WebKit regression/visual checks.
6. Publish gated client, supply complete migration and rollback procedure; do not claim production migration until operator executes it.

Rollout: install additive SQL after current schemas. Existing data is backfilled silently; historical dates with no reliable operation timestamp are marked historical. Weekly targets begin when the leader first sets a goal. Missing SQL leaves reading/group/sync functioning and an explanatory message on the new page. Rollback code via previous Git commit; retain additive tables and existing records, disable only achievement triggers if needed.
