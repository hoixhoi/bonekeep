# Sunken Reach source artwork

These four PNGs were created with OpenAI image generation for v30.0.0 and are
preserved as source assets. `sources.json` records each source path, generator,
release and SHA-256 digest.

| Source | Contents |
|---|---|
| `heroes.png` | Corsair, Tidecaller, Pearlkeeper and Harpooner, five poses each |
| `monsters.png` | Reef Crab, Lantern Eel, Drowned Mariner, Tide Jelly, Shell Golem and Abyss Sovereign, five poses each |
| `scenes.png` | Six panoramas in two columns and three rows |
| `skills.png` | Eight skill icons in four columns and two rows |

The source character atlases have real alpha transparency. Runtime sheets are
byte-for-byte copies under `assets/characters/`. Crop metadata selects each
actor and pose. `actions5` records idle, walking, windup, impact and down poses.
Guard, evade, hurt, recovery and victory reuse these poses. Existing v29
actors retain their separate repaired `actions18` assets.

`tools/build_sunken_reach_assets.py` registers reviewed integer crop windows,
visible bounds, foot pivots, portrait crops, icon crops and environment crops in
`assets/catalog.json`. Each seafarer has an `impact_tip` rectangle for weapon or spell art extending
above the neighboring fallen pose. The renderer draws it at the scale and origin
of the impact frame to keep the two silhouettes separate. Each road uses a crop
from its own panorama. Older catalog records
and artwork remain intact.

Run these commands to reproduce and validate the mappings and crops.

```sh
python3 tools/build_sunken_reach_assets.py
python3 tools/build_assets.py
python3 tools/build_assets.py --check
```

`build_assets.py` generates animation, UI and environment GDScript maps from the
catalog and verifies source hashes, integer bounds and derived crop pixels.
Keep the source atlases, metadata and Godot `.uid` files. Do not commit import
caches or local saves. Runtime rendering and save checks are documented in
[VALIDATION.md](../../VALIDATION.md).
