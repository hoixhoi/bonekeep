# v19.0.0-test1 validation

Verified with Godot 4.7.2.stable.official.ed1daf0bf in isolated temporary save profiles. This release builds on the exact complete v18 ZIP and extends the remaining Stage 1 response effects.

## Automated checks — PASS, 316 assertions

| Suite | Assertions | Coverage |
|---|---:|---|
| response_effects_v19_check | 53 | Success-only trails/whiff, actual snapshot positions, delayed one-shot landings, fatal-fall deduplication, Recover/Revive recipients and HP, zero-heal suppression, death cleanup, pause/x2, Reduce Motion, caps/reset and Stage 1 boss responses. |
| reaction_presentation_check | 36 | Retained v18 3D Guard/Disrupt, event anchors, damage/charge behavior, lifecycle/cap, motion and landing continuity. |
| reaction_animation_check | 83 | Right-side input, death/revival, knockdown/evade lifecycle and viewport boundaries. |
| reaction_ui_check | 35 | Existing warning/NOW/success prompts and timing. |
| reaction_check | 32 | Responses, charges, HP, boss cycle, complete Auto/manual/idle comparison runs. |
| travel_response_check | 77 | 2x retreat and all three wave transitions; original/restored hero travel. |

Exact logs and machine-readable results are in `docs/qa/v19`. Natural Auto clears in 92.5 simulated seconds; manual-response run clears with 1,364 party HP; idle comparison loses. These full-run summaries match v18. Travel samples 2,796 eligible hero movements, zero frozen, across all three wave transitions and the boss approach.

## Engine and visual checks

Godot import/script initialization completed without script/import errors. Eight deterministic PNG stills at 864×1536 are in `previews/v19`, with capture_results.json recording successful saves: sidestep/whiff, Recover, Revive rising/standing, failed landing, Disrupt monster landing, simultaneous healing and sidestep, and reduced-motion healing. Real 3D meshes were rendered with OpenGL Compatibility on Mesa llvmpipe; sprites remain readable and UI layering is retained. The final renderer log contains only the virtual-display VSync warning, no script/rendering errors. No gameplay video.

## Files and artwork

`build_assets.py --check` passes for 25 actors, 334 frames, 16 skill icons, 8 portraits and 14 environment layers. `source_preservation.json` compares every baseline v18 project path and SHA-256 of all production/source asset files. No original artwork or catalog files were replaced.

The ZIP packager writes MANIFEST.json, then verifies every current project entry, unique paths, CRC, sizes and SHA-256 before publishing the archive. Baseline validation/handoff files are retained under docs/art/history; earlier logs/screenshots are historical evidence only.

## Limits

This is targeted Stage 1 verification, not a fresh full twelve-stage regression. Phone/tablet hardware FPS, mobile/Web exports and prolonged-device performance have not been measured. The shared campaign controller, Fighter engine and combat rules remain unchanged. Software-rendered stills do not establish device performance.
