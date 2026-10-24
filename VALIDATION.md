# v27.2.0 validation

Godot **4.7.2.stable.official.ed1daf0bf**, Compatibility renderer. Automated checks use isolated temporary XDG save profiles.

## Full regression — 5,368 assertions PASS

| Suite | Assertions | Coverage |
|---|---:|---|
| animation_check | 1,625 | 54 actors, 798 poses and action/release timing |
| reaction_animation_check | 83 | Recoil, death/revive and viewport boundaries |
| reaction_ui_check | 35 | Right responses and warning/NOW/success prompts |
| reaction_check | 32 | Damage, charges, fixed boss cycle and trial outcomes |
| campaign_check | 44 | Menus, campaign rewards, upgrades and persistence |
| gameplay_check | 45 | Travel, attacks, projectiles, casts, pause and route outcomes |
| crystal_check | 67 | Earlier saves, cave campaign and expansion abilities |
| travel_response_check | 77 | Doubled retreat and movement from actual landing positions |
| reaction_presentation_check | 36 | Guard/Disrupt presentation and anchors |
| response_effects_v19_check | 53 | Sidestep, revive/recover, landings and clocks |
| boss_presentation_v20_check | 60 | Arrival/enrage/defeat, Perfect hold and buffered input |
| boss_effects_v21_check | 59 | Boss warnings, Perfect Guard and enrage effects |
| wolf_presentation_v23_check | 123 | Wolf motion, charge and 3D fire |
| wolf_awakening_v23_check | 47 | Crimson 3D wolf awakening and lifecycle |
| campaign_reactions_v24_check | 730 | Shared campaign reactions, identities, payloads and complete original routes |
| inferno_v25_check | 72 | Inferno heroes, skills, responses, migration and six complete journeys |
| sky_ruins_v26_check | 116 | Sky heroes, skills, responses, migration and six complete journeys |
| frostfall_check | 134 | Winter skills, mixed parties, practice isolation and six complete corrected campaign journeys |
| frostfall_motion_check | 1,242 | Pure rendering, pivots, bounds, Sky Vault timing, pause/×2 and motion on/off combat equality |
| frostfall_world_check | 628 | Five-region scenery routing, proportions, edge coverage and deterministic/reduced snowfall |
| v27_compatibility_check | 60 | Stable v26 IDs, full v26 saves, both published v27 save migrations and idempotent reloads |

All twenty-one suites passed in one full run after the integration. The runner retains every v26 suite and adds the winter checks plus explicit compatibility coverage. Fixtures update total counts and the next region after stage 24; existing behavioral assertions remain. Logs and the aggregate report are in `docs/qa/v27_corrected`.

All twelve Inferno/Sky route results exactly match v26’s final logs: simulated duration, remaining HP and boss special count. The comparison uses the final Sky rerun recorded by v26, rather than its earlier intermediate report. See `v26_journey_comparison.json`.

Corrected Frostfall practice completes natural travel, four encounters and the Frost King in **175.6 simulated seconds**, with **4,275 / 5,640 HP**, using the base winter party and restored campaign specials. Save bytes, wallet, selected party and progression remain unchanged. All six winter campaign routes also clear with the existing upgraded fixture; detailed outcomes are in `frostfall_check.log`.

## Saves and identity preservation

The compatibility suite loads a real schema 4 v26 fixture containing all sixteen hero ranks, thirty-two skill ranks, twenty-four star results, a reordered Inferno/Sky party, wallet and all preferences. It verifies exact retention, zero appended slots, correct Frostfall unlocking and save/reload idempotence.

Separate fixtures for releases 27.0.0 and 27.1.0 relocate the published winter IDs to heroes 16–19, skills 32–39 and stages 24–29, preserving original-region entries, wallet and options. Corrected saves retain schema 4 and are not relocated twice. This preserves stored values; it cannot recover v26 entries already overwritten or truncated by an earlier v27 save. See `docs/v27_v26_integration.md`.

## Desktop rendering

Thirty-two native 864 × 1536 PNGs in `previews/v27_corrected` cover camp, all five campaign regions, all four winter training views, the three-page twenty-hero picker, retained Inferno/Sky combat with right responses, living enemies in every winter first encounter, the Frost King, pause, Reduce Motion, isolated practice, and six camera/scroll contact sheets.

Captures use desktop OpenGL Compatibility on Mesa llvmpipe. Every draw preserves actors, projectiles, statistics, camera and clock. Scenery stays within preview gutters; practice preserves saved bytes and wallet. Reviewed views show all regions correctly routed, readable tabs/cards, restored response warnings and complete winter silhouettes. The only capture warning concerns unsupported VSync in the virtual display; there are no script/render errors. `capture_results.json` records all successful frames.

## Assets and provenance

`python3 tools/build_assets.py --check` passes for **54 actors, 798 source poses, 40 skill icons, 20 portraits and 43 environment textures**. The catalog audit proves all 44 v26 actors, skill IDs 0–31, portraits, effects and environment mappings are unchanged, with Frostfall appended. See `asset_integration.json`.

All **383 images tracked by v26** and all **325 images tracked by the published v27.1 commit `8fb13c4`** remain byte-identical. `source_preservation.json` records both baselines. Refined character crops, pivots, source hashes and scenery remain preserved; previous QA and previews remain historical. Original v26 and v27.1 validation are archived under `docs/art/history/`.

## Scope

Desktop simulation and software-rendered stills were tested. Mobile/Web exports, hardware FPS and device endurance were not tested. No gameplay video or exported build was produced. `MANIFEST.json` remains the original v20 package inventory.
