# Original transparent avatars

The owner supplied a 30-avatar reference. `original-v1.png` was redrawn and alpha-matted using the image generation tool, with only the characters/objects on transparent background; circular backgrounds come from the existing light/dark app styles.

Compatibility is keyed by the original stored emoji string, never by an array position, member name or database row order. `avatars/catalog.js` explicitly maps every one of the existing 30 values to one illustrated subject, including dolphin vs whale, bee vs ladybug and penguin vs bird. Variation selectors are recognized without rewriting persisted values. Unknown values get a neutral silhouette rather than being silently replaced by another preset. Uploaded photos take precedence.

Original cloud payloads and author snapshots continue storing their existing avatar key. No migration, bulk profile update or avatar reselection is required. Shared rendering handles selectors, header, profile, local/shared posts and replies, checkins, member roster, achievement collections and popup previews.

The single browser-cached atlas is selected with explicit SVG viewport coordinates. Runtime layout uses the existing avatar sizes; source art is centered and transparent in both themes. Generated originals remain in the workspace generated_images directory.
