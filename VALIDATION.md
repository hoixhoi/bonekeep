# v26.0.0 validation

Godot **4.7.2.stable.official.ed1daf0bf**, Compatibility renderer, isolated temporary
XDG save profiles. All **2,870 assertions in 17 suites passed**.
Machine-readable results and per-suite logs are in `docs/qa/v26/`.

| Suite | Assertions | Result |
|---|---:|---|
| animation_check | 1315 | PASS |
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
| campaign_reactions_v24_check | 606 | PASS |
| inferno_v25_check | 72 | PASS |
| sky_ruins_v26_check | 116 | PASS |

After the final sprite/crop and HUD text adjustments, the animation, reaction UI
and Sky Ruins suites passed again: **1,466 assertions** in
`docs/qa/v26/final_checks/`. The isolated interactive preview also passed its
headless startup smoke check.

## Campaign, abilities and saves

The Sky Ruins suite loads a schema-4 v25 save and verifies all twelve existing
hero ranks, twenty-four skill ranks and eighteen stage results, together with
wallet, reordered party and options. Arrays append four/eight/six zero defaults;
new hero selection, upgrades and completed progress survive save/reload.

Touch checks cover the fourth training/campaign region and both eight-hero
picker pages. Skill checks verify exact MP costs and primary/splash damage,
projectile release timing, piercing-shot geometry, permanent skill power,
three acid ticks and refresh/expiry, four Elixir healing ticks, coexistence
with Druid regeneration and stopping healing on death. Actual Guard, dodge,
interrupt and revival outcomes are checked, along with reordered mixed-party
keyboard/touch responses, pause, ×2 and Reduce Motion.

All six new routes complete through real authored waves, boss attacks,
sequential unlocks and normal rewards using rank-12 Sky heroes with rank-3
skills. Duplicate completion notifications cannot duplicate rewards. The
existing v24 suite also completes all twenty-four stages with its upgraded
older party and compares boss payloads with the base controller.

Earlier reaction timing, movement/landing/revival, source values, projectile
protection, recovery windows and boss/wolf presentation regressions pass.
These runs establish integration for the tested upgraded configurations,
not unupgraded balance or every possible party.

## Assets and rendering

The asset consistency check covers **44 actors, 638 frames, 32 skill icons,
16 portraits and 28 environment layers**, plus the existing spirit-wolf effect.
All **133 pre-existing image files** and earlier catalog entries match the
v25 baseline `e08eabfed66be7ac6560226edcd9825a1ea02fe3`.
See `docs/qa/v26/source_preservation.json`.

All nineteen active and retired new-source hashes match their provenance
records. `python3 tools/build_assets.py --check` passes; the final editor import
contains no script errors.

The capture tool creates twenty controlled **864 × 1536** Compatibility PNG
fixtures covering the campaign/training/picker, all six opening environments,
ordinary skill releases, pause/×2, four actual responses, dragon warning/enrage,
Reduce Motion and real victory/rewards. It asserts that drawing preserves the
logical camera/unit positions and that displayed enemy HP stays within its
maximum. Final capture results are under `previews/v26/capture_results.json`.

These are controlled renderer fixtures using Mesa llvmpipe under Xvfb, not
playthrough recordings or device performance measurements. The virtual display
can report unsupported VSync; the capture command uses the Dummy audio driver
because this environment has no audio device.

## Reproduce

```sh
python3 tools/run_checks.py --godot /absolute/path/to/godot --output docs/qa/v26
python3 tools/build_assets.py --check
godot --audio-driver Dummy --path . --script res://tools/capture_sky_ruins_v26.gd
godot --path . --script res://tools/preview_sky_ruins_v26.gd
```

Open the project once to import assets before CLI checks on a fresh checkout.
Capture and interactive preview require a graphical display. The preview uses
`sky_ruins_v26_preview.cfg`, separate from player progress. Rebuild instructions
and source/crop provenance are in `docs/art/sky_ruins_v26.md`.

No mobile/Web export, hardware performance test, gameplay video or ZIP was
produced. `MANIFEST.json` remains the original v20 package inventory.
Prior v25 documentation is preserved under `docs/art/history/`.
