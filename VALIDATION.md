# v22.0.0-test1 validation

Godot **4.7.2.stable.official.ed1daf0bf**, Compatibility renderer, isolated temporary save profiles. The v20 validation is preserved at `docs/history/VALIDATION_v20.md`.

## Automated checks — 1,498 assertions PASS

| Suite | Assertions | Coverage |
|---|---:|---|
| animation_check | 726 | All original 25 actors/334 frames, source bounds, legacy pose maps, release timing, visual skins, portraits. |
| fenfang_sprite_v22_check | 240 | New 20-frame atlas/sequence content and bounds, release/state timing, ordinary wolf isolation, actual Perfect/ordinary Guard effects, clocks/lifetimes/caps/reset, original edge retreat/landing/recoil/death positions. |
| boss_presentation_v20_check | 60 | Arrival/enrage/Perfect holds, buffering, pause/×2/Reduce Motion, death/rewards, natural Auto/manual comparisons. |
| response_effects_v19_check | 53 | Sidestep snapshots/whiff, one-shot landings, recovery/revival, recipients and effect lifecycle. |
| reaction_presentation_check | 36 | Guard/Disrupt meshes/anchors and retained landing behavior. |
| reaction_animation_check | 83 | Recoil, input, death/revival and viewport boundaries. |
| reaction_ui_check | 35 | Existing warning/NOW/success feedback and response controls. |
| reaction_check | 32 | Damage/charges, fixed move cycle and complete battle outcomes. |
| travel_response_check | 77 | Doubled retreat, landing/stand/walk and wave transitions. |
| campaign_check | 44 | Campaign progression and stage behavior. |
| gameplay_check | 45 | Walking, melee/projectile release, revival, route/Boss victory and restart. |
| crystal_check | 67 | Existing cave actors/stages/skills. |

Every suite was executed. Relevant suites were rerun after the logical-boundary fix and the new edge regressions; the machine-readable report consolidates their latest passing runs. Logs are under `docs/qa/v22`. Legacy asset-count assertions now account for the new dedicated actor while retaining their original 25-actor pose checks.

Natural Auto/manual old-skin/new-skin comparisons preserve frame-by-frame Boss positions, HP, party HP, responses, move history, duration and win. Auto retains 1,379 party HP and 89.4167 simulated seconds; manual retains 1,364 HP and 115.9333 seconds. A separate edge fixture found a 4.74-pixel Disrupt difference when new sprite widths fed into landing bounds. The fix retains the original wolf envelope; regression coverage compares old/new positions and displayed feet during Disrupt, Guard recoil and death at screen x=650 and x=750.

`python3 tools/build_assets.py --check` passes: **26 actors / 354 source frames / 16 skills / 8 portraits / 14 environment layers**, plus catalog-backed four-frame enrage VFX. Accepted generated sheets pass strict source/output containment QC with no empty or paste-clamped frames. All existing production image files remain byte-identical to the imported baseline. New body art reassembles byte-for-byte from the preserved processed frames.

## Real rendered evidence

Twelve **864×1536** desktop OpenGL Compatibility PNGs in `previews/v22` cover arrival, idle, all four windups, Perfect Guard/contact debris, enrage, enraged warning, defeat and Reduce Motion. Every draw preserves logical camera and actual unit positions. The renderer is Mesa llvmpipe OpenGL 4.5 on a temporary dummy Xorg display; no script/render errors, only an unsupported virtual-display VSync warning. The temporary display was stopped after capture.

`fenfang_v22_comparison.png` shows warning, Perfect Guard and enrage together; `fenfang_v22_battle_detail.png` provides a closer battlefield view. These are real game captures with deterministic QA fixtures, not generated mockups. Captures establish appearance and draw-state preservation; they do not measure hardware performance.

## Reproduce

Open `project.godot` with Godot 4.7.2 once to import assets, or run `godot --headless --editor --path . --import`. Then run:

```sh
python3 tools/run_checks.py --godot /absolute/path/to/godot --output docs/qa/v22
python3 tools/build_assets.py --check
```

PNG capture uses `tools/capture_fenfang_v22.gd` and needs a graphical display. No gameplay video was requested or created. Mobile/Web exports and phone/tablet performance remain unmeasured. `MANIFEST.json` still describes the original delivered v20 ZIP; this release is a Git branch update.
