# Isolated character animation atlases

Every visual actor uses eighteen authored poses: two idle, four walking,
attack anticipation/impact/recovery, cast anticipation/impact, hurt, falling,
down, victory, special anticipation/impact and defense. The 54 actors therefore
have 972 frames, including 174 newly generated poses. Each actor keeps its own
native pixel scale, body height and facing direction; larger bosses retain their
larger artwork and runtime scale.

Original sheets are retained unchanged. `art_source/animation_repairs` contains
the original actor metadata, raw image-generation outputs, reviewed extraction
windows, anchors, uniform per-actor scaling and source hashes. The crop audit
records corrections to existing contaminated frames. New artwork follows the
individual actor's existing design and equipment. Repacking does not generate
poses by duplicating or deforming old frames.

Each derived atlas has six columns and three rows. Cell dimensions are chosen
per actor to accommodate its largest full silhouette, with at least eight clear
pixels on every side. Runtime frame rectangles enclose only that pose's visible
alpha. Weapons and detached spell effects may contain multiple components.
Catalog pivots are relative to each crop and preserve foot or flight anchoring.

Existing frame indices are retained. Legacy actors append slots 10–17; Crystal
and Frostfall append special impact and defense at 16–17. Inferno and Sky Ruins
append walking passing poses at 16–17, giving walk order `[2,16,3,17]`, and use
the existing defense artwork at 15. Optional evade aliases retain their meanings.
Idle uses 2 fps and walking 8.5 fps. Combat still owns every release event and
action duration.

`visibility_reference` stores the original pose maps, body heights and horizontal
extents. Reaction clamps use that original geometry and cadence because their
results can be committed to combat positions. Legacy mouse targeting likewise
uses original selection rectangles. Updated sprite geometry is used for drawing
and decorative effects. Save data, content IDs and release strings are unchanged.

All five regional floor-strip calls in `ParallaxWorld.draw_back` use zero top
fade, making the fighting lane opaque across all thirty stages. Floor geometry,
textures, tinting, scrolling, clipping and foreground effects retain their
existing values.

Reproduce the reviewed atlases and generated maps with:

```sh
python3 tools/build_actor_atlases.py
python3 tools/build_assets.py
python3 tools/build_assets.py --check
python3 -m unittest discover -s tools -p test_build_assets.py
```

Review sheets are written under `previews/animation_repairs`. The floor fixture
compares all thirty stage floors at mirrored tile seams against opaque reference
renders. The display parity fixture compares release events, damage, position
trajectories, targeting bounds and saved bytes with a baseline snapshot, using
isolated temporary save profiles. These checks supplement the existing Godot
suite; their outputs must be recorded separately from historical QA.
