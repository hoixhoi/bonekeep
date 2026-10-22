# v25.0.0 validation

Godot **4.7.2.stable.official.ed1daf0bf**, Compatibility renderer, isolated
temporary XDG save profiles. All **2,320 assertions in 16 suites passed**.
Machine-readable results and per-suite logs are in `docs/qa/v25/`.

| Suite | Assertions | Result |
|---|---:|---|
| animation_check | 1005 | PASS |
| reaction_animation_check | 83 | PASS |
| reaction_ui_check | 35 | PASS |
| reaction_check | 32 | PASS |
| campaign_check | 44 | PASS |
| gameplay_check | 45 | PASS |
| crystal_check | 67 | PASS |
| travel_response_check | 77 | PASS |
| reaction_presentation_check | 36 | PASS |
| response_effects_v19_check | 53 | PASS |
| boss_presentation_v20_check | 60 | PASS |
| boss_effects_v21_check | 59 | PASS |
| wolf_presentation_v23_check | 123 | PASS |
| wolf_awakening_v23_check | 47 | PASS |
| campaign_reactions_v24_check | 482 | PASS |
| inferno_v25_check | 72 | PASS |

## Campaign and save coverage

The new Inferno suite loads a real schema-4 v24 save and checks retained wallet,
party, options, eight hero ranks, sixteen skill ranks and twelve stage results.
Four new hero upgrades, eight skills and six stars expand with zero defaults;
new party selections and the final campaign result survive a save/reload.

Touch input opens the Inferno training group, selects all four heroes, swaps a
party member without duplicates, opens the third campaign region and starts an
unlocked stage. The suite checks all four right-side responses, ordinary skill
cost/cooldown, Blade Storm area damage, Ice Lance projectile/root, Blizzard's
actual interrupt, Holy Light's party healing, Sanctuary's revival/shield, Whip
Lash's hit/root and Summon Fang's successful dodge/counter. Pause freezes combat.

All six new stages complete their authored waves and bosses through the normal
menu, stars, sequential unlock and reward flow using an Inferno party with
rank-12 heroes and rank-3 skills. Each run executes boss attacks; duplicate
completion notifications do not grant duplicate rewards. The existing v24
integration suite also completes all eighteen stages with its older upgraded
party, and compares campaign boss payloads with the base controller.

Earlier reaction timing, source stats, upgraded abilities, projectile protection,
recovery windows, landing/revival movement, multi-wolf ownership and boss/wolf
presentation checks pass. The animation suite exercises all 34 actors and their
478 source frames using the explicit semantic pose maps. These journey runs
establish integration for the tested upgraded parties; they do not establish
unupgraded balance or every party combination.

## Rendered evidence

Thirteen actual **864 × 1536** OpenGL Compatibility PNGs in `previews/v25/` cover
the new campaign and hero pages, each stage's opening encounter, final boss
warning, Guard success with frost/holy/spirit-wolf effects, enrage, reduced motion
and a normal victory/reward. `capture_results.json` labels each controlled
fixture. Rendering preserves the logical camera and unit coordinates.

The images were inspected at native size using Mesa llvmpipe under Xvfb.
`docs/qa/v25/render_capture.log` contains no script/runtime errors; the virtual
display reports unsupported VSync. These are deterministic renderer fixtures,
not playthrough recordings or device performance measurements. The isolated
interactive preview also passed a headless startup smoke check.

## Asset integrity and reproduction

`python3 tools/build_assets.py --check` passes: **34 actors, 478 source frames,
24 skills, 12 portraits and 21 environment layers**, plus the registered spirit
wolf effect. All 91 pre-existing image files and original catalog entries match
the v24 baseline `b8ee4835ba980d0d2585927f9e4217eac476d0c4`. All 13 new raw source
hashes match their records. See `docs/qa/v25/source_preservation.json`.

```sh
python3 tools/run_checks.py --godot /absolute/path/to/godot --output docs/qa/v25
python3 tools/build_assets.py --check
godot --path . --script res://tools/capture_inferno_v25.gd
godot --path . --script res://tools/preview_inferno_v25.gd
```

Open the project once to import assets before running CLI checks on a fresh
checkout. Capture and interactive preview commands need a graphical display.
The preview uses `inferno_v25_preview.cfg`, separate from player progress.
Art regeneration is documented in `docs/art/inferno_v25.md`.

`git diff --check` passes. Prior v24 validation and handoff are preserved in
`docs/art/history/`. No mobile/Web export, hardware performance test, gameplay
video or ZIP was produced. `MANIFEST.json` remains the original v20 package
inventory; v25 is a Git release.
