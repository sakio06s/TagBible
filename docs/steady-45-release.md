# 不住前行：連續 45 天每日讀經

Pending production SQL execution. Do not merge/deploy the new frontend rule before the focused SQL migration succeeds.

- Keep internal ID `steady_21` to preserve its artwork/reference mapping. Display condition: 完成連續45天每日讀經. Threshold: 45.
- Count distinct, valid scripture dates in exact consecutive runs, excluding future dates; do not use the halo's three-day grace or a rolling 30-day count.
- Retain existing reading/checkin history and accumulated consecutive progress. This is not a restart from day one.
- Recall all existing awards for this medal once, including their old badge events/notifications, while privately backing up full original rows in `tagbible_ach.rule_resets`.
- Passive synchronization cannot immediately restore a recalled award. A valid newly activated checkin inside a qualifying 45-day run permits re-earning. This includes repairing a recent missing date; the existing backfill rules are unchanged.
- Once legally earned under the new rule, the award remains permanent. The reset is idempotent and never recalls new-rule awards on rerun.
- Other badges, halos, notes, group activity and limited Christmas awards are unchanged.

## Production order

1. Run ONLY `cloud/upgrade-steady-45.sql` as database owner in Supabase SQL Editor for project `mddbzoagloktnwoszuvj`. No production DB connection is available to the agent. This migration is transactional; it backs up before recall, enables RLS and revokes client access to the backup.
2. Confirm successful completion. Optional verification:

```sql
select definition->>'condition' as rule, definition->>'threshold' as threshold
from tagbible_ach.config where id='steady_21';
select count(*) as recalled_and_backed_up
from tagbible_ach.rule_resets
where achievement_id='steady_21' and rule_version='consecutive_45_v1';
```

3. Merge/deploy the frontend, then verify the new rule and progress in the live app.

The backup has original award/event/notification JSON, saved last scripture date and reset time. Do not blindly restore old award JSON while the new rule remains active; restoration requires reverting the rule/functions as a coordinated rollback.

## Validation

`sh tests/steady45-db.sh` uses a named disposable Docker fixture only: all-old-award recall, 44/45 boundary, retained progress, interruption, recent-date repair, future dates, passive synchronization, private backup/permissions, once-only re-award notices and idempotent rerun.

Core, verse mapping and Chromium/WebKit achievement UI checks cover threshold/text/progress and original artwork behavior.

Full achievement SQL regression suite passed as well. Its historical-notification assertion was narrowed to personal events: pre-existing group-start notices are unrelated to historical personal unlocks (the old assertion also failed on the unmodified main branch).
