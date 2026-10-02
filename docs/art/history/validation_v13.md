# v13.0.0-test1 validation

Validated with official Godot 4.7.2.stable.official.ed1daf0bf on Linux. All test runs use isolated save profiles. See docs/qa/v13 for exact logs and test_results.json.

## Reproduced and corrected problems

The same 83-assertion input/animation suite was run against the untouched v12 controller and the corrected v13 controller. v12 reproduced nine failed assertions covering four problems; v13 passes all 83.

1. Successful evasion cancelled an ally's paid, unreleased Recover. It now preserves in-flight casts.
2. Death during guard stun or hero evasion could retain a hurt/walk pose indefinitely. HP-zero death now supersedes temporary animation poses.
3. A revived hero jumped from the fallen body's recoil position to its combat anchor. Revival now starts where the body lies and eases back over 0.65 simulation seconds.
4. Wide fallen Cleric/Wizard poses and enemies reacting near the right boundary could be cropped. On-screen reaction/death sprites now remain inside the viewport margins without changing world positions or source artwork.

## Automated checks

| Suite | Assertions | Result |
|---|---:|---|
| Character animation | 726 | PASS |
| Response input and animation lifecycle | 83 | PASS |
| Reaction warnings and success UI | 35 | PASS |
| Reaction combat and full-stage runs | 32 | PASS |
| Windridge campaign | 44 | PASS |
| Movement, animation and combat | 45 | PASS |
| Crystal Caverns expansion | 67 | PASS |
| **Total** | **1,032** | **PASS** |

Checks include right-side mouse/touch-event hitboxes, even/odd keyboard mappings, echo rejection, pause/x2, charges, interrupt, normal/perfect guard, correct/wrong evasion, temporary knockdown, death, revival, reset, menus, saved-party preservation and all twelve stages. The Stage 1 controller's natural Auto run cleared in 91.3 simulation seconds; timed manual responses cleared in 118.0 seconds; unanswered threats lost in 109.1 seconds. These are deterministic simulation runs, not a human playtest.

The catalog build check passes: 25 actors, 334 source frames, 16 skills, 8 portraits and 14 environment layers. Production assets, preserved art sources and catalog bytes match the v12 archive. Shared Fighter/battle controllers are unchanged.

## Rendering and delivery

31 fresh 864 × 1536 engine-rendered PNG captures plus two contact sheets are under previews/v13. Still rendering used OpenGL compatibility with Mesa llvmpipe. Checked response buttons/briefing, PREPARE/NOW, successful interrupt/guard/evade, failed/wrong reactions, edge clipping, death during stun/evade, revival, the Stage 1 boss, pause and x2. No gameplay video. A virtual-display V-Sync capability warning is environmental; no scene/resource/script errors occurred.

A fresh cache-free project import and main-scene smoke launch are recorded in docs/qa/v13. Final source/reference checks are recorded in docs/v13_delivery_check.json. The packager verifies all project paths, unique ZIP entries, CRC, lengths and SHA-256 against MANIFEST.json; regenerable import/Python caches are excluded. Every path from the complete v12 ZIP is retained, with requested code/version/documentation updates and new QA files.

Physical mobile touch, device performance and Windows/mobile exports were not tested. Synthetic touch-event tests validate the game's own hitboxes and mappings. Historical v11/v12 validation files and older previews describe their respective versions only.
