# Inferno Bastion art — v25

The reference is the user's attached Inferno Bastion gameplay screenshot. New
artwork was generated for this expansion with OpenAI image generation. The
reference is retained in the task conversation, not copied into a runtime atlas.

`art_source/inferno/` preserves the unmodified generation outputs. `sources.json`
records their SHA-256 hashes. The nine character sheets are also used unchanged
under `assets/characters/`; six environments and eight skills are integer crops
of their preserved source atlases. The floor and spirit wolf retain their source
pixels. All earlier production and historical artwork remains unchanged.

The character art direction is a detailed, dark-outline pixel RPG style:

- Samurai: black tied hair, crimson scarf, black/red armor and katana.
- Frost Mage: pale hair, blue hood, gold-edged robes and crystalline staff.
- Priest: blonde hair, white/gold hooded robes and a radiant staff.
- Beast Tamer: brown hair, green cloak, leather equipment, whip and blue wolf.
- Enemies: flame imp, molten slime, winged fire drake and horned lava hound.
- Boss: a large, clawed obsidian demon with orange magma cracks and curved horns.

Each actor source contains sixteen poses in four columns and four rows. The
actual generated sheet dimensions, rather than requested dimensions, determine
the integer cell boundaries. Within each cell, alpha bounds determine the crop;
the horizontal anchor is the cell center and the foot anchor is the last visible
row. `base_height` uses the first idle crop. New characters have two walking
poses; old actors retain their original ten/sixteen-frame layouts and pose maps.

The source order is idle, idle, walk, walk, attack anticipation, attack release,
recovery, cast anticipation, cast release, hurt, falling, down, victory, special
anticipation, special release, defense. The optional `guard` pose selects defense;
Beast Tamer's response pose selects its spirit-summoning anticipation.

The six background crops depict a ruined approach, lava gorge, chained bridge,
burned cathedral, fortress gate and demon-faced bastion. A separate scrolling
basalt/lava floor and shallow foreground lip provide movement at different camera
speeds. New scenery and sprites use the project's nearest texture filtering.

To reproduce derived crops and runtime maps from the preserved sources:

```sh
python3 tools/build_inferno_assets.py
python3 tools/build_assets.py
python3 tools/build_assets.py --check
```

The first command changes only the new entries and crops. `assets/catalog.json`
remains the runtime source of truth; edit its metadata deliberately rather than
editing generated GDScript. The generated skill icons share the existing UI frame
geometry. The spirit-wolf texture is registered under the catalog's `effects` map.

The generated environments and characters are an initial art set. The six boss
encounters use five new silhouettes; the gate warden and final tyrant share the
demon sheet with different tint, scale, stats and encounter behavior.
