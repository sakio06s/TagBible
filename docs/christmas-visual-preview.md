# Christmas 2026 visual preview — revision 3

Preview only. Do not merge or promote until the user approves.

## Current presentation

- Reading-page DOM, padding, text sizes, line heights and arrangement remain unchanged.
- Removed the large reading-page hero and homepage progress card.
- Only the existing live header uses the new soft illustrated village; its seasonal height is 94.5px, 50% above the original 63px.
- Removed the repeated village watermark from the reading surface. Twelve small ornament motifs (holly, bell, pine, bauble, snowflake, stocking, candy cane, gift, bow, star, candle, pinecone) form separate left/right compositions with varied spacing, size and rotation. The low-opacity edge layer is noninteractive and never changes reading geometry.
- Progress card is the first block in achievementBody, above the weekly group task. Both light/dark modes use the same red/gold/evergreen design.
- First event introduction has no progress bar and uses the selected wreath medal. Its viewed flag uses the existing synced personal seenActivity record, without a new table. It waits for account/achievement sync and avoids active inputs, selections and dialogs. The flag follows normal personal sync; simultaneous first opens on offline devices are not an atomic server claim.
- Original navigation text, badge IDs and actions remain intact. Seasonal SVG snowman/tree/candy cane/stocking/Bethlehem star artwork is added and removed at the existing event boundaries.

## Backup and restoration

Original interface snapshot: `backups/christmas-2026/original-interface.zip`, exact original files from commit `0839cff`. File SHA-256 values are in the adjacent manifest.json. This backup contains public interface/configuration files only, no secret keys or user data.

The event layer never overwrites saved light/dark/system preferences. At the existing configured close time, the season attribute, task card, intro and seasonal nav SVGs are removed. The original 63px header, original nav symbols, background and layout apply automatically. Historical earned medals remain in the collection.

No checkin rules, dates, server endpoints, migrations, databases or selected medal artwork were changed. Personal user content is not deleted or reset.

## Verification

`tests/christmas-visual-preview.cjs`: introduction once after refresh, viewed flag persistence, no homepage hero/task, identical visible reading-child geometry with/without seasonal styles, header exactly +50%, aligned nav icons, task first in achievements, image loading and no overflow at 320/390/430px, both themes, details/collection/unlock, all other tabs (group/history/profile), end-of-event restoration.

`tests/limited-ui.cjs`: Chromium + WebKit automatic boundaries, theme preferences, progress, privacy, once-only merged unlocks and permanent archive.

Preview screenshot script substitutes synthetic account/RPC/scripture fixtures only. It does not write to Supabase. Set PREVIEW_ORIGIN/PREVIEW_SHARE for screenshots of deployed assets; PREVIEW_IGNORE_CERT=1 is an isolated runner option for this environment's proxy certificate. Captures use mobile browser viewports, not physical device photos.
