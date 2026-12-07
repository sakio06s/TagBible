# Illustrated medals

`medals-v1.png` is a transparent 41-medal atlas redrawn with the image generation tool from the owner's supplied TagBible reference on 2026-12-07. No labels are baked into the icons. The first 27 medals are round personal awards; the last 14 are hexagonal group awards.

Original generation is retained in the workspace under generated_images. Runtime selection uses explicit icon bounds in achievements/icons.js (the generated atlas has small placement variations), not approximate equal-cell cropping. SVG viewports select original pixels without modifying or resampling the source image; all medals share one browser-cached image. IDs and criteria remain unchanged. The atlas is only referenced when a collection, task medal or unlock prompt is rendered, keeping the daily reading startup independent of the illustrated asset download.
