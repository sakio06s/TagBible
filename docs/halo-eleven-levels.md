# Eleven-stage halo progression

Prepared for release; production SQL has not been executed by the agent. Apply the focused migration before merging the frontend change.

The first six stages remain at 3/6/9/12/15/18 consecutive days. New later stages:

| Day threshold | Colors | Rings | Stars |
| --- | --- | --- | --- |
| 21 | green/purple | 1 | 0 |
| 24 | green/purple | 2 | 1 |
| 27 | pink/cyan | 1 | 1 |
| 30 | pink/cyan | 2 | 2 |
| 33+ | metallic gold | 3 | 3 |

Ring widths, the 5px gold radial band, ring-edge star placement, large-avatar aura rules and the existing three-day repair grace are preserved. All rendering uses explicit rings/stars/family metadata; it no longer infers the final style from level 10.

## Production

1. Run only `cloud/upgrade-halo-eleven-levels.sql` in Supabase SQL Editor. It backs up the old halo definitions privately in config under `_halos_before_11_v1`, expands the halo unlock check constraint from 10 to 11, and upserts only halo configuration. It does not delete readings, unlocks, medals, notices or groups; repeating it preserves the original backup.
2. Confirm SQL execution, then merge and deploy the matching frontend configuration and renderer. Existing records recalculate through the normal overview/synchronization path.

Do not run the full achievement installer for this focused update.

## Verification

- Core day boundaries through day 33 and beyond.
- Chromium/WebKit visual geometry for every stage at avatar sizes 28–62px, exact circle counts/widths/star counts, aura contexts and unchanged layout.
- Full achievement SQL suite, including private/self/peer levels, grace/repair, immutable weekly targets and once-only notifications.
- `sh tests/halo-eleven-levels-db.sh`: disposable legacy 10-stage fixture → focused migration twice → original 2020 unlock retained, old config backed up only once, exact 21/24/27/30/33 thresholds and 1/2/1/2/3 rings plus 0/1/1/2/3 stars, level-11 insert allowed.
