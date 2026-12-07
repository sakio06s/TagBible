# Illustrated medals

`medals-v2.png` replaces the original ornate artwork with 41 soft pastel, sculpted gold-rim illustrations generated from the owner's updated reference on 2026-12-07. The first 27 awards are circular and the final 14 group awards are hexagonal. Although the reference header says 42, its categories and icons still total 41; no award or criterion has been added.

The PNG is the original transparent generation, copied without resampling or pixel edits. Explicit bounds and circular/hexagonal SVG clips in achievements/icons.js select each medal and exclude stray edge pixels. Stable IDs preserve all earned awards. The same artwork appears in lists, collections, detail cards and unlock prompts; locked awards use the existing grayscale treatment. Source generation remains in the workspace generated_images directory. No database migration is needed.

## Regular group hexagons (v0.20.13)

All 14 group medals now use exact regular hexagon clips and gold SVG rims with six equal sides. The point-up width/height ratio is sqrt(3)/2. Atlas artwork is normalized horizontally within that outline instead of inheriting the generator's too-wide silhouettes. Circle medals, source PNG, stable IDs and award data are unchanged. All list/card/popup uses share the same SVG renderer.
