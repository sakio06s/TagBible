# Christmas 2026 illustrated preview

Preview branch only. Do not promote or merge until the visual review is approved.

- Two wordless snow-village illustrations, same scene and focal point for light/dark themes.
- WebP assets: 348 KB light / 393 KB dark; only the selected theme is requested while the event is active.
- Responsive hero above the home activity card. Existing live header, navigation and reading controls remain interactive.
- Gold-edged enamel activity card, larger progress track, featured limited collection, medal detail and unlock treatment.
- Selected wreath medal is unchanged. No changes to config, core rules, server, migration or normal checkin behavior.

Verification:

```
PLAYWRIGHT_SKIP_VALIDATE_HOST_REQUIREMENTS=1 PLAYWRIGHT_BROWSERS_PATH=/workspace/work/browsers node tests/limited-ui.cjs
PLAYWRIGHT_SKIP_VALIDATE_HOST_REQUIREMENTS=1 PLAYWRIGHT_BROWSERS_PATH=/workspace/work/browsers node tests/christmas-visual-preview.cjs
```

Set `PREVIEW_ORIGIN` to render the actual Vercel preview assets. The screenshot script substitutes a synthetic test account and achievement responses only; it does not write to Supabase. Screenshots use a mobile browser viewport, not physical device captures. Home shows a 6/10 fixture; detail shows an earned 10/10 fixture. Both use the existing server-response structure. Screenshots are generated at 320, 390 and 430 pixels wide and 1000 pixels high.

Original design-board comparison requires the original image file or a downloadable source URL. Do not label a recreated board as the user's original.

Verified on Vercel preview `tagbible-7ofx48ehj-shane-lin.vercel.app` (a7f89eb): 320/390/430 px home and medal detail in both themes, loaded background images, no horizontal overflow or page errors. Existing achievement UI and annotations passed Chromium and WebKit. Config, core, database files and selected medal match main exactly.
