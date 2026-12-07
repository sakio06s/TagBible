# Original 42-avatar sheet

Replace the avatar illustration source with Shane's supplied 1122 × 1402 JPEG, 224793 bytes. The committed `assets/avatars/shane-sheet-v2.jpeg` is byte-identical to that attachment, SHA-256 `6302995f48367908723575c8805e7ec386c18dabcaf5b6c95ada89a569aff0d2`.

The sheet contains six columns and seven rows. Existing 30 emoji keys keep their meanings and IDs; the last two rows map to the existing 12 additional avatar keys. Existing saved selections upgrade on rendering. Uploaded personal photos take precedence as before. No account records, stored emoji, cloud data or achievement rules change.

SVG view boxes select the individual illustrations directly from the original JPEG; no redrawing or image re-encoding is involved. The SVG content has circular clipping so the source sheet's light circular background has no square corners. Existing avatar dimensions and halo geometry remain unchanged.

Based on main `5ec7460d2424416f427046e6f8fff412332149da`, in the independent `codex/avatar-original-sheet` branch/worktree. No commits or files from PR #39 are included in the change.

Validation:

- `node tests/avatars-core.cjs`: all 42 key mappings, variation selectors, grid positions, bounds, source SHA-256, photo and unknown-key fallback safety.
- `CHROMIUM_ONLY=1 node tests/avatars-ui.cjs`: actual app entry, all 42 saved selections without reselection, header/profile/roster/picker consistency, uploaded-photo preservation, selection/save/reload, 320/390/430px layouts, light/dark screenshots manually inspected.
- `node tests/achievements-core.cjs`: halo boundaries, grace periods and medal definitions.
- Existing `tests/achievements-ui.cjs` executed in Chromium through an in-memory harness selecting `/usr/bin/chromium` and the JPEG fixture MIME type: own/peer collection privacy, avatar halos, leader goal, deferred notifications and mobile navigation passed. No unrelated test file edits are committed.

Tests use synthetic local accounts and mocked network responses. WebKit and physical iPhone testing are unavailable in this environment; the downloaded WebKit runtime lacks required system libraries.
