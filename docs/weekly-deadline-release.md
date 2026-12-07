# Weekly task deadline update

Deploy v0.20.7, then run cloud/upgrade-weekly-deadline.sql once in the Supabase SQL Editor: https://supabase.com/dashboard/project/mddbzoagloktnwoszuvj/sql/new

The incremental patch requires the existing achievement schema. It adds a server receipt timestamp, changes the weekly cutoff to Saturday 23:59:59… Asia/Taipei, settles elapsed weeks before late completion changes, and recalculates currently open weeks. A completion at Sunday 00:00 is excluded from the previous week. A late backfill still remains in personal history and cumulative group checkins. A cancelled completion reactivated after the cutoff receives a new receipt timestamp. Duplicate active writes retain their original receipt time.

Already finalized weeks and permanent awards are preserved. No rows are deleted. The patch is transactional and repeatable. New installations can use cloud/upgrade-achievements.sql instead.

Validation: full isolated PostgreSQL achievement suite plus exact midnight boundary, delayed settlement, late cancellation/reactivation, and repeatable incremental patch; Chromium/WebKit mission reward and responsive light/dark layout checks.
