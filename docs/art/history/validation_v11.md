# v11.0.0-test1 validation

Verified with Godot 4.7.2.stable.official.ed1daf0bf.

## Source restoration

- All 14 restored hero / cave enemy / cave boss PNGs are byte-identical to their entries in the authoritative v7.0.0 ZIP.
- Frame boxes, grounded pivots, base heights and hero portrait crops match v7 exactly.
- The other 11 actor kinds retain their legacy ten-pose mappings and decoded pixels, also compared against v7.
- Every runtime resource path resolves. The two unused cave atlases and old composite background are no longer preloaded.
- assets/catalog.json is canonical. tools/build_assets.py --check passes source hashes, transparency, integer frame bounds, semantic indices, UI pixels and generated GDScript checks.
- Skills share 348×348 integer pixel crops and the same rendered frame. Dedicated portraits are generated from original source pixels.
- All original v10 source PNGs were preserved in production folders or art_source. The later v10 art is archived rather than overwritten.

## Automated checks

| Suite | Assertions | Result |
|---|---:|---|
| Animation | 726 | PASS |
| Reaction UI | 35 | PASS |
| Reaction combat | 32 | PASS |
| Campaign / progression | 44 | PASS |
| Existing movement / combat | 45 | PASS |
| Crystal expansion | 67 | PASS |
| Total | 949 | PASS |

Animation checks exercise all 334 source poses across 25 actor kinds, all walk cycles, basic and magical windup / impact / recovery, specials, down / falling, victory, reduced motion, ranged weapon attacks, boss visual skin selection and dedicated v7 portraits. Damage releases once at the original release event.

Reaction checks preserve v10 warning lifecycle, actual success timing, wrong / failed response handling, healing and revival priority, charges, MP independence, automatic targeting, pause, x2 and saved roster preservation.

All twelve stages complete under the existing automated campaign controller. First-stage results match v10: timed manual input wins in 117.1s with 1364 HP; Auto wins in 90.4s; no skill input loses in 107.25s. These are automated simulations rather than human playtests.

## Visual checks

Thirty in-engine still PNGs were rendered at 864×1536 with OpenGL compatibility on a virtual display. Review covers the four restored hero pages, party and camp, all six cavern environments, all six bosses with complete silhouettes, restored battle portraits, common pixel icon frames, preparation / NOW / recovery warnings and actual success feedback. Four review sheets group key screenshots. No gameplay video.

Boss screenshots deliberately place the boss within the visible arena to inspect its windup pose; this is QA-only positioning in the capture tool. Runtime movement and spawn positions are unchanged. Human reaction timing, physical touch, audio and mobile exports were not tested.

## Package checks

The release source ZIP includes project.godot, scenes, scripts, production textures, canonical data, preserved sources, tools, documentation and still previews. tools/package_project.py verifies the central directory, unique entries, CRC, complete file set, sizes and SHA-256 values for every manifest-listed file. Regenerable .godot caches, .import sidecars and Python caches are omitted. Godot rebuilds them on first import.
