# Original transparent avatars

The owner supplied a 30-avatar reference. `original-v1.png` was redrawn and alpha-matted using the image generation tool, with only the characters/objects on transparent background; circular backgrounds come from the existing light/dark app styles.

Compatibility is keyed by the original stored emoji string, never by an array position, member name or database row order. `avatars/catalog.js` explicitly maps every one of the existing 30 values to one illustrated subject, including dolphin vs whale, bee vs ladybug and penguin vs bird. Variation selectors are recognized without rewriting persisted values. Unknown values get a neutral silhouette rather than being silently replaced by another preset. Uploaded photos take precedence.

Original cloud payloads and author snapshots continue storing their existing avatar key. No migration, bulk profile update or avatar reselection is required. Shared rendering handles selectors, header, profile, local/shared posts and replies, checkins, member roster, achievement collections and popup previews.

The single browser-cached atlas is selected with explicit SVG viewport coordinates. Runtime layout uses the existing avatar sizes; source art is centered and transparent in both themes. Generated originals remain in the workspace generated_images directory.

## Additional set (v0.20.3)

`extra-v1.png` contains twelve additional transparent illustrations in a separate atlas: deer, squirrel, hedgehog, dove, lamb, otter, mountains, crescent moon, open Bible, olive branch, strawberry and ringed planet. The existing original atlas and all first-30 mappings are unchanged. New entries are appended with unique stable keys; the shared renderer chooses the atlas and exact bounds from each entry. No schema migration or changes to previously saved choices are involved.

## Transparent supplied-style sheet (v0.20.12)

The original 42-avatar JPEG has no alpha channel and includes pale circular discs. `shane-sheet-v3.png` is the background-removed RGBA version produced with the image editing tool. Both the page background and source discs were removed; white subject details are retained. Original JPEG stays unchanged for reference. Atlas dimensions, all 42 viewport positions, stored keys and IDs stay identical to v2. User photos and halo geometry are unchanged. No database changes or reselection are required.

Validation: `python tests/avatar-transparency.py` checks each of the 42 transparent margins, retained opaque subjects and white parts of panda/rabbit/dove/lamb; core mapping and Chromium/WebKit avatar and achievement UI checks cover saved identity, all contexts, light/dark themes and mobile layouts.
