# v27.1.0 validation

Godot **4.7.2.stable.official.ed1daf0bf**, Compatibility renderer. Automated checks use isolated temporary XDG save profiles.

## Automated checks — 3,159 assertions PASS

| Suite | Assertions | Coverage |
|---|---:|---|
| animation_check | 1,036 | 35 actors, 494 distinct crops, semantic poses and unchanged release timing |
| reaction_animation_check | 83 | Original recoil, death/revive and viewport boundaries |
| reaction_ui_check | 35 | Warning/NOW/success prompts and response layout |
| reaction_check | 32 | Damage, charges, fixed boss cycle and complete trial outcomes |
| campaign_check | 44 | Original campaign, upgrades, preferences, rewards and persistence |
| gameplay_check | 45 | Travel, attacks, projectiles, casts, pause and route outcomes |
| crystal_check | 67 | Original cavern campaign, migration, party swaps and complete stage runs |
| travel_response_check | 77 | Doubled recoil, movement from actual landings and wave transitions |
| reaction_presentation_check | 36 | Guard/Disrupt effects, anchors and retained motion |
| response_effects_v19_check | 53 | Sidestep, landings, recovery/revive, lifecycle and clocks |
| boss_presentation_v20_check | 60 | Arrival/enrage/defeat, Perfect hold, pause/×2 and input buffering |
| frostfall_check | 113 | Legacy saves, hero/skill integration, isolated practice, and full runs of all six winter stages |
| frostfall_motion_check | 862 | Pure render sampling, grounded pivots, selection bounds, Sky Vault timing/fallback, identical combat with motion on/off, pause and ×2 |
| frostfall_world_check | 616 | Panorama/road proportions, viewport coverage, bounded landmark drift, old floors, deterministic snowfall and Reduce Motion |

All fourteen suites passed in one complete run. Logs and the aggregate report are in `docs/qa/v27_refined`. The animation fixture was updated from 384 to 494 source poses; gameplay behavior assertions were retained. After the final menu sizing and release-label correction, campaign, cavern and Frostfall suites passed a further 224 assertions; their logs are in `menu_followup/`. The final capture also verifies the corrected camp, training and party-picker scale.

Frostfall practice still clears in **163.4 simulated seconds** with **4,593 / 5,640 HP**, exactly matching v27.0.0. Stages 13–18 all clear with the existing rank-12 heroes / rank-2 skills. Motion-on/off simulation comparisons preserve every unit dictionary, position, projectile, statistic, camera value and combat-clock step, including pause and ×2.

## Rendered evidence

Thirty 864 × 1536 PNGs in `previews/v27_refined` were rendered through desktop OpenGL Compatibility on Mesa llvmpipe: fourteen menu/gameplay views, ten 16-pose actor contact sheets, and six stage scroll sheets. Review covers live combat, the Frost King, pause, Reduce Motion, source-pose ground anchors, road seams at cameras 1535/1536/1537, and extreme landmark drift. All six stage previews preserve their clipping gutters. Capturing frames leaves logical battle state unchanged.

The final hero and enemy sheets have no visible crop fragments or cut-off silhouettes. Full wings, weapons and the Frost King axe arc render correctly. The road blends into the panorama and foreground crystals remain below combat. The only capture warning is the virtual graphics driver’s unsupported VSync setting; no script or rendering errors occurred.

## Assets and preservation

`python3 tools/build_assets.py --check` passes for **35 actors, 494 source frames, 24 skill icons, 12 portraits and 29 environment textures**. All 160 refined character crops are distinct within their actor; maximum boundary alpha is 2/255, and every runtime character sheet matches its recorded source bytes. See `refined_atlas_review.json`.

Every one of the **251 image files tracked by v27.0.0 commit `cd543b1`** remains byte-identical; see `source_preservation.json`. New originals, drafts, SHA-256 records, explicit crops and pivots are preserved under `art_source/frostfall/refined_*`. Original v27 validation is retained in `docs/art/history/validation_v27.md`, with its logs and captures unchanged.

`MANIFEST.json` remains the original v20 package inventory. This change supplies the Git project and stills; no ZIP, export or gameplay video was produced.

## Scope

Desktop simulation and software-rendered stills were tested. Mobile/Web exports, hardware FPS and long-running device performance were not tested.
