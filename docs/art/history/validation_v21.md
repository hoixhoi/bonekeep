# v21.0.0-test1 validation

Godot **4.7.2.stable.official.ed1daf0bf**, Compatibility renderer, isolated temporary save profiles. Baseline: the Git import of the complete v20 project. Previous validation is retained in `docs/art/history/validation_v20.md` and `docs/qa/v20`.

## Automated checks — 435 assertions PASS

| Suite | Assertions | Coverage |
|---|---:|---|
| boss_effects_v21_check | 59 | Shared warning/NOW state and availability, front/rear warning slot and render budget, actual Boss Perfect contact, deduplication, clocks, enrage burst/aura, reduced motion, alpha-clipped crack cache, cleanup, reset resource bounds, natural Auto/manual V21 on/off equality. |
| boss_presentation_v20_check | 60 | Safe intro/enrage, real Perfect hold, input buffering/revalidation, shake, death/rewards/reset, full live presentation on/off comparisons. |
| response_effects_v19_check | 53 | Actual Sidestep/miss, one-shot landings, Recover/Revive meshes, lifecycle/caps/clocks. |
| reaction_presentation_check | 36 | Guard/Disrupt meshes/anchors, retained motion/landing behavior. |
| reaction_animation_check | 83 | Input, recoil, death/revive, viewport boundaries. |
| reaction_ui_check | 35 | Existing warning/NOW/success prompts. |
| reaction_check | 32 | Damage/charges, Boss cycle, complete Auto/manual/idle outcomes. |
| travel_response_check | 77 | Doubled retreat and forward travel from actual landing points. |

Six legacy fixtures disable the V20 presentation clock because they measure simulation seconds. V20/V21 suites exercise the live clock. V21's natural on/off pairs retain V20 presentation in both runs: identical HP, response counts, move history, simulated time, stars, earned coins and playback frames. Auto finishes with 1,379 HP, 89.4167 simulated battle seconds, 5,580 playback frames; manual finishes with 1,364 HP, 115.9333 seconds, 7,196 frames. Both earn 144 coins and three stars. Checks use isolated profiles and do not modify player saves.

## Actual rendered evidence

Twelve 864×1536 PNGs in `previews/v21` rendered with desktop OpenGL Compatibility on Mesa llvmpipe: PREPARE, NOW, Guard unavailable, pause, Perfect contact, expanding shockwave, awakening, persistent enrage, Boss death cleanup, and reduced-motion warning/Perfect/enrage. Every capture confirms logical camera and actor positions are restored after drawing. Essential prompts and controls remain visible.

`previews/v21/capture_results.json` records the engine, outcomes, event counts, and 30-frame observations per same-scene on/off configuration:

| Fixed scene | V21 off median / p95 | V21 on median / p95 |
|---|---|---|
| Boss windup | 64.641 / 79.332 ms | 74.063 / 87.007 ms |
| Enraged Boss | 54.269 / 70.786 ms | 59.692 / 73.112 ms |

These are wall-clock frame observations on this software-rendered desktop, not hardware/mobile FPS guarantees. Initial full-resolution warning observations were about 171 ms median; the final warning-only mode reuses the same two viewports at 432×480 without MSAA. Existing responses restore 864×960 / MSAA 2×. V21 creates no additional viewport; repeated-reset checks confirm event/warning nodes return to the six camera/environment/light children. The virtual display reports an unsupported V-Sync warning, without script/render errors.

## Source integrity and delivery

`python3 tools/build_assets.py --check` passes: 25 actors, 334 source frames, 16 skills, eight portraits and 14 environment layers. `docs/qa/v21/source_preservation.json` compares all tracked baseline paths against Git, verifies unchanged artwork and protected gameplay/generated source. Original PNGs, catalog, shared battle/Fighter/rules/motion and V20 presentation are preserved. Runtime pose cracks are memory-only alpha-clipped overlays.

Version advances to `21.0.0-test1`; the save schema is unchanged. `MANIFEST.json` remains the original V20 ZIP inventory. This delivery updates the workspace and includes scripts, tools, QA, documentation and stills; no new ZIP was produced. The later requested video demo is under `recordings/bonekeep-v21-boss-effects-demo.mp4`, with event evidence in `docs/qa/v21/video_capture.json`. It uses scripted showcase positions, real battle responses/enrage/death, offline Movie Maker frames and an edited slow-motion replay; encoded FPS does not establish live device performance.

## Limits

This is targeted first-stage verification. Mobile hardware, Web/mobile exports, hardware GPU profiling and extended device play have not been performed. Render fixtures use known actor positions; natural complete-stage checks cover actual travel and combat behavior.
