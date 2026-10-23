# v20.0.0-test1 validation

Godot **4.7.2.stable.official.ed1daf0bf**, isolated save profiles, exact complete v19 baseline.

## Automated checks — 376 assertions PASS

| Suite | Assertions | Coverage |
|---|---:|---|
| boss_presentation_v20_check | 60 | Safe arrival/enrage, actual Perfect, pause/x2/Reduce Motion, input buffer/revalidation, capped shake/motion, death/rewards/reset, full Auto/manual presentation-on/off comparisons. |
| response_effects_v19_check | 53 | Actual Sidestep snapshots/whiff, one-shot landings, recovery/Revive meshes, recipients, lifecycle/caps/clocks. |
| reaction_presentation_check | 36 | Guard/Disrupt meshes/anchors, retained motion/landing behavior. |
| reaction_animation_check | 83 | Input, recoil, death/revive, viewport boundaries. |
| reaction_ui_check | 35 | Existing warning/NOW/success prompts. |
| reaction_check | 32 | Damage/charges, Boss cycle, complete Auto/manual/idle outcomes. |
| travel_response_check | 77 | Doubled recoil, original/restored hero travel and wave transitions. |

The six legacy suites use original simulation-second fixtures with the new presentation clock disabled. The separate v20 suite exercises live holds and full presentation-on/off pairs at 60 Hz. Both Auto and manual clear with identical final HP, response counts, Boss move history, stars and simulated duration between each pair. Auto: 1,379 HP, 89.4167 simulated battle seconds, 146 held playback frames. Manual: 1,364 HP, 115.9333 seconds, 171 held frames. The added playback frames equal intentional holds exactly.

Existing travel regression: 2,796 eligible movement samples, zero frozen. Logs and machine-readable results are under docs/qa/v20.

## Rendered evidence

Twelve 864×1536 PNGs in previews/v20, successfully rendered with desktop OpenGL Compatibility on Mesa llvmpipe: arrival, paused arrival, enrage, four windups, Perfect Guard hold, Boss defeat/results and reduced-motion cues. Each draw preserves the logical camera and actual unit positions. HUD and controls remain fixed.

Still fixtures use known positions and trigger outcomes solely for QA; natural full-stage checks use the actual travel/combat flow. The virtual display emits only an unsupported-VSync warning, with no remaining script/render errors. No new gameplay video.

## Source and package integrity

build_assets.py --check validates 25 actors, 334 frames, 16 skills, 8 portraits and 14 environment layers. All 100 production/source asset files are byte-identical to v19. Catalog, shared battle/Fighter/rules and v19 effect implementations are unchanged. All 377 baseline project paths remain; v19 handoff/validation are also preserved under history.

MANIFEST.json inventories every deliverable project file. The ZIP packager verifies complete entry set, duplicate paths, CRC, sizes and SHA-256. Only regenerable editor/import/Python caches are excluded; original/source art, tools, historical QA and current stills are included.

## Limits

This is targeted Stage 1 verification, not a new twelve-stage regression. Phone/tablet hardware profiling, mobile/Web exports and prolonged-device performance remain unmeasured. Software-rendered stills do not establish device performance.
