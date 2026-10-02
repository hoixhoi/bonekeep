# v14.0.0-test1 validation

Official Godot 4.7.2.stable.official.ed1daf0bf on Linux; isolated save profiles. Exact logs and controller hashes are under docs/qa/v14.

## Requested changes

1. Full response retreat is exactly twice the v13 value: clamp(height × 0.29, 34, 48) × 2, or 68–96 canvas pixels. The 2.0 multiplier follows the clamp; animation durations and combat positions are unaffected. This covers enemy interrupt knockdown, successful party evasion and failed-hit hero recoil. Viewport margins can limit the displayed displacement beside an edge.
2. Ahead-of-formation heroes no longer stand still while the road/background advances. Both battle controllers move eligible heroes by the route's actual per-frame advance from their current combat positions, with vertical regrouping within the movement budget. The camera considers the living party during travel. Rest, root, casting, temporary knockdown, death and pause remain valid movement gates.

The old v13 controller reproduced 2,388 frozen samples out of 2,796 eligible between-wave samples. With the final v14 controllers, the natural full Stage 1 Auto run samples all three cleared waves and the boss approach: 2,796 eligible hero samples, zero frozen samples, stage won. A dedicated fixture also verifies all eight hero kinds, actual position changes and changing walking frames when heroes are 210 pixels ahead of their old formation destination.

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
| Travel and doubled response retreat | 77 | PASS |
| **Total** | **1,109** | **PASS** |

The seven existing suites ran through run_checks.py and the added travel suite ran independently on the final modified controllers. Release-only version/documentation updates followed; no controller changes followed these runs. The evidence JSON records controller hashes and this assembly explicitly. run_checks.py now runs all eight suites in one command and uses a version-specific output directory.

Catalog/source verification, a cache-free import, a main-scene smoke launch, complete archive path/hash checks and fresh OpenGL still comparisons are recorded with this delivery. Exact assets/catalog and production/preserved source artwork match v13; the shared Fighter pose/timing implementation is unchanged. Skill IDs, damage values, charge timings and the save format are preserved.

## Rendering and limits

previews/v14 contains fresh engine still comparisons from the original v13 controller and corrected v14 controller: retreat before/after, real first/second-wave marches and full-screen context. Capture-state JSON records world positions, walk frames and route progression. No gameplay video. Earlier previews and docs/qa/v13 describe v13 only.

Rendering uses OpenGL compatibility with Mesa llvmpipe. Virtual-display V-Sync warnings are environmental. Physical mobile touch/performance and device exports were not tested. All v13 project paths remain in the complete ZIP; regenerable Godot/import/Python caches are excluded. MANIFEST.json is regenerated and verified by the packager.
