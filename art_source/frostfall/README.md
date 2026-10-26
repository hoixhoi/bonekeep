# Frostfall source art

Generated for the user's v27 winter gameplay reference. These PNGs are preserved originals; do not paint over, rescale or replace them. `sources.json` records their SHA-256 digests.

- `party.png`: four heroes × five poses, facing right. Row order: Dragoon, Rune Witch, Bard, Trapper.
- `legion.png`: six monsters × five poses, facing left. Row order: snow yeti, ice wraith, frost drake, snow wolf, ice slime, Frost King.
- `landscapes.png`: two columns × three rows of northern panoramas.
- `skills.png`: four columns × two rows; Glacier Thrust through Frost Snare in skill-ID order.

The sprites have real transparency. Row/column boundaries vary slightly; the explicit reviewed rectangles in `assets/catalog.json` are authoritative. Preserve the whole sheet and its faint spell alpha. Never infer new frame boxes from connected components.

The catalog records actor foot anchors, portrait/icon crops, landscape crops and source hashes. `python3 tools/build_assets.py` reproduces the UI/environment crops and runtime mappings. The original `actions5` sheets are preserved as historical art; current runtime actors use the refined sheets below.

## v27.1 refinement

- `refined_heroes/`: individual Dragoon, Rune Witch, Bard and Trapper sources, with sixteen poses each.
- `refined_enemies/`: individual snow yeti, ice wraith, frost drake, snow wolf, ice slime and Frost King sources, with sixteen poses each.
- `refined_environment/`: six individual 1536 × 1024 landscapes, the 2172 × 724 snow road and a transparent 1536 × 1024 foreground layer.

The `actions16` order is two idle frames, four walking frames, attack windup/impact/recovery, cast windup/impact, hurt, falling, down, victory and special windup. Special release uses cast impact. Runtime copies, reviewed integer crops, explicit ground pivots and SHA-256 provenance are recorded in `assets/catalog.json`. Original portraits and skill icons continue to use the original atlases. Preserve generated originals and any retained drafts; do not infer replacement pivots from stray low-alpha pixels.
