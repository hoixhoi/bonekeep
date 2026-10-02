# v18.0.0-test1 validation

Combined v17 motion polish and v18 Guard/Disrupt 3D effects, based on the complete v15 archive. Verification used Godot 4.7.2.stable.official.ed1daf0bf with isolated temporary save profiles.

## Automated checks — PASS, 263 assertions

| Suite | Assertions | Coverage |
|---|---:|---|
| reaction_presentation_check | 36 | Real Guard/Disrupt events, mesh types/layers, impact anchors, success-only spawning, pause/x2, cleanup/cap, reduced motion, retained damage/healing, landing/rise/travel. |
| reaction_animation_check | 83 | Right-side mouse/touch/key mapping, response lifecycles, failure/death/revival, viewport boundaries, actual landing positions. |
| reaction_ui_check | 35 | Existing warnings, NOW, response availability, successful feedback and presentation timing. |
| reaction_check | 32 | Original party/stats, responses, charges, damage, boss cycle, full Auto/manual/idle stage runs. |
| travel_response_check | 77 | Doubled actual retreat, original/restored-four travel, all three real wave transitions. |

Machine-readable results and exact logs: `docs/qa/v18/test_results.json` and adjacent `.log` files. Natural Auto and manual runs clear the stage; the idle comparison loses as expected. Travel checks sample 2,796 eligible hero movements across all three transitions with zero frozen samples. Historical visual-offset/return-to-anchor assertions were updated to the approved v15 actual-landing rule.

## Real renderer inspection

Six PNG stills in `previews/v18`: Guard contact, Disrupt shatter, Disrupt landing, failed landing, standing at landing and party Sidestep. Captured using OpenGL Compatibility, Mesa llvmpipe software rendering, at 864×1536. Meshes render transparently over the arena, original artwork remains visible, and response controls/prompts remain intact. The short Wizard beam and shattered ring share an endpoint; the shield follows the protected hero.

The renderer reports one virtual-display VSync warning. No script or rendering errors in the final capture log. No gameplay video was produced.

## Files and artwork

`tools/build_assets.py --check` passes for 25 actors, 334 source frames, 16 skills, 8 portraits and 14 environment layers. `tools/verify_source_preservation.py` compares every baseline project path and byte-checks production/source artwork against the full v15 ZIP; see `docs/qa/v18/source_preservation.json`.

The packager regenerates MANIFEST.json and verifies the complete current file set, unique ZIP entries, CRC, sizes and individual SHA-256 values. Godot regenerates import caches on first open. Historical v14/v15 validation/handoff files remain under `docs/art/history` and are not new results.

## Limits

These are targeted first-stage checks and desktop software-rendered stills. No phone/tablet hardware profiling, Web/mobile export testing, or fresh full twelve-stage regression was performed. The shared campaign controller, Fighter engine, balance rules, catalog and original art are unchanged. No device FPS/performance claim is made.
