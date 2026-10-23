# Frostfall source art

Generated for the user's v27 winter gameplay reference. These PNGs are preserved originals; do not paint over, rescale or replace them. `sources.json` records their SHA-256 digests.

- `party.png`: four heroes × five poses, facing right. Row order: Dragoon, Rune Witch, Bard, Trapper.
- `legion.png`: six monsters × five poses, facing left. Row order: snow yeti, ice wraith, frost drake, snow wolf, ice slime, Frost King.
- `landscapes.png`: two columns × three rows of northern panoramas.
- `skills.png`: four columns × two rows; Glacier Thrust through Frost Snare in skill-ID order.

The sprites have real transparency. Row/column boundaries vary slightly; the explicit reviewed rectangles in `assets/catalog.json` are authoritative. Preserve the whole sheet and its faint spell alpha. Never infer new frame boxes from connected components.

The catalog records actor foot anchors, portrait/icon crops, landscape crops and source hashes. `python3 tools/build_assets.py` reproduces the UI/environment crops and runtime mappings. The new `actions5` semantic layout has five authored images, with deliberate pose reuse for windups and recovery.
