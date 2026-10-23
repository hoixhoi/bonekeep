# Sky Ruins art — v26

The user's attached Sky Ruins gameplay screenshot supplies the visual direction:
sunset clouds and floating ivory citadels, blue crystals and navy/gold banners,
four distinctive heroes and aerial or mechanical opponents. New artwork was
generated with OpenAI image generation. The reference remains in the task
conversation; it is not used as a runtime sprite atlas.

## Preserved sources

`art_source/sky_ruins/` preserves the unmodified PNG generation outputs.
`sources.json` records SHA-256, generator and release for all thirteen active
sources: ten character sheets, one six-scene atlas, one floor and one eight-icon
atlas. Initial sheets with overlapping pose effects remain under `retired/`,
with their own source hashes. Six sheets were regenerated with roomy gutters and
smaller baked-in effects; the runtime owns their projectiles and response FX.
Production character sheets and the floor are byte-for-byte copies. Environment,
portrait and skill images are integer crops without resampling or repainting.
Earlier source and production artwork remains unchanged.

The four hero designs follow the reference:

- Valkyrie: blonde hair, winged white/gold helm, teal cloak and luminous spear.
- Monk: bald martial artist, amber robes, prayer beads and golden fist/chi effects.
- Alchemist: green hair and broad green hat, brass goggles and emerald potions.
- Sniper: red hair and scarf, dark coat, goggles and a long rifle.

Five ordinary enemy sheets depict the stone gargoyle, red-haired purple-winged
harpy, gold-ringed purple arcane eye, cyan whirlwind and brass automaton. The
storm dragon has a separate large boss sheet with obsidian scales and blue
lightning. Heroes face right and enemies face left.

## Atlas contract

Each actor has sixteen poses in a four-column/four-row sheet. Actual source
dimensions determine integer cell boundaries. Visible alpha bounds (alpha > 8)
define each crop, excluding near-invisible generation dust from the metadata
without changing source pixels. Reviewed windows in the importer exclude stray
neighbor-pose fragments for Monk, Whirlwind, Brass Automaton and Storm Dragon;
some windows extend into otherwise empty gutters to keep attack effects whole.
The original cell's horizontal center and last visible row define the anchor. The first
idle crop supplies `base_height`, keeping runtime scale relative to that actor.

Pose order: idle, idle, walk, walk, attack anticipation, attack impact, recovery,
cast anticipation, cast impact, hurt, falling, down, victory, special anticipation,
special impact, defense. Heroes map defense to `guard`; Valkyrie's `evade` also
uses defense. These semantic mappings are stored explicitly in the catalog.
Two walk frames follow the v25 new-character convention.

Four dedicated portraits are close head-and-torso crops of the first idle pose.
Their source crops match the battle card's 85:136 aspect ratio, preserving face
proportions without including the heroes' full weapons. Eight
skill tiles are ordered Sky Pierce, Aegis Wing, Meteor Fist, Chi Guard, Acid Flask,
Elixir Mist, Piercing Shot and Suppress Fire, corresponding to skill IDs 24–31.
Icons use the existing shared in-game frame rather than a second source frame.

The 1536×1024 scenery source supplies six 512×512 integer crops: approach, aerie,
observatory, bridge, foundry and citadel. The separate 2172×724 stone floor is
used for the walkable lane and shallow foreground. Mirrored runtime repeats
retain identical seam edges. All new assets use the game's nearest filtering.

## Rebuild

```sh
python3 tools/build_sky_ruins_assets.py
python3 tools/build_assets.py
python3 tools/build_assets.py --check
```

The Sky Ruins importer only writes this expansion's catalog entries and derived
images. It preserves all previous actors, skills, portraits, environments and
effects. `assets/catalog.json` remains authoritative; the three generated
GDScript asset maps must be rebuilt with `tools/build_assets.py`, not edited by
hand. No generated Godot import cache belongs in Git.

This is the first Sky Ruins art set. Six boss encounters use the six new enemy
silhouettes with separate encounter definitions; only the final encounter uses
the storm-dragon sheet. Desktop rendered fixtures establish appearance, not
mobile performance.
