# Frostfall creature animation refinement

These image-generation sources expand the six winter creatures from five
poses to sixteen: Snow Yeti, Ice Wraith, Frost Drake, Snow Wolf, Ice Slime and
the Frost King. Each final 1254 × 1254 RGBA sheet is preserved here under its
actor key and copied byte-for-byte to
`assets/characters/enemies/frostfall_refined/`. `sources.json` records the
SHA-256 digest, dimensions and frame-boundary alpha review for each source.
Do not paint over, rescale, clean alpha or replace these originals.

Generation referenced the original `assets/characters/enemies/frostfall_legion.png`
(SHA-256 `bc98627cf3fe7f935279f66affee9898f08397de3960f10fc2a8b18e19fd1ceb`),
retaining each creature's design, colors, left-facing orientation and pixel
shading. A second image edit reduced each sprite within its cell to provide
separate gutters and preserve complete weapons, wings, tails, crowns and
contained spell effects. The original five-pose legion remains unchanged.

The sixteen authored poses are row-major: idle and breathing idle (0–1),
four walking or drifting phases (2–5), attack anticipation, impact and recovery
(6–8), cast anticipation and impact (9–10), hurt recoil (11), falling and down
(12–13), victory (14), and special anticipation (15). Special impact uses 10.

Explicit per-row rectangles and per-pose ground anchors in `assets/catalog.json`
are authoritative; the image generator's spacing is not an exact uniform grid.
The Wraith uses a consistent imaginary ground anchor below its floating body.
Scale uses standing source body height: Yeti 175, Wraith 175, Drake 171, Wolf
154, Slime 165 and Frost King 174 pixels. Spell trails and raised weapons do
not increase the baseline body scale.

All 96 poses were inspected in the source sheets and in the actual Godot
contact-sheet captures in `previews/v27_refined/poses_*.png`. Complete silhouettes,
stable ground/hover anchors and distinct action states were confirmed. The
maximum alpha at frame boundaries is 1/255 for five sheets and 2/255 for the
Drake's faint residual wisps; no visible body or weapon touches a crop edge.
The original faint alpha noise is retained. In-memory catalog validation,
96 distinct cropped-frame hashes and all six source/runtime byte comparisons
also passed.
