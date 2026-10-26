# v27.0.0 validation

Godot **4.7.2.stable.official.ed1daf0bf**, Compatibility renderer. Automated checks use isolated temporary XDG save profiles.

## Automated checks — 1,571 assertions PASS

| Suite | Assertions | Coverage |
|---|---:|---|
| animation_check | 926 | All 35 actors, 384 source frames, semantic action/release poses and original cave boss skins |
| frostfall_check | 113 | Legacy saves; all hero selectors; new skills/costs/timing; revival, roots, stun, evasion, buff scaling/expiry; mixed parties; fixed trial; full practice and all six winter campaign stages |
| campaign_check | 44 | Original campaign, menu interactions, upgrades, preferences, reward idempotence, persistence |
| crystal_check | 67 | Original cavern campaign, migration, party swaps, complete six-stage runs and old expansion skills |
| gameplay_check | 45 | Travel, attacks, projectiles, casts, pause, route completion, victory/loss and expanded atlas |
| reaction_animation_check | 83 | Original reaction input, recoil, death/revive and viewport boundaries |
| reaction_ui_check | 35 | Warning/NOW/success prompts and response layout |
| reaction_check | 32 | Damage, charges, fixed boss cycle and complete trial outcomes |
| travel_response_check | 77 | Doubled recoil, movement from actual landing positions and wave transitions |
| reaction_presentation_check | 36 | Guard/Disrupt effects, anchors and retained motion |
| response_effects_v19_check | 53 | Sidestep, landings, recovery/revive effects, lifecycle and clocks |
| boss_presentation_v20_check | 60 | Arrival/enrage/defeat, Perfect hold, pause/×2, input buffering and Auto/manual comparisons |

The old atlas-size and UI-coordinate fixtures now include the expanded content and layout. Gameplay behavior assertions remain in place. The initial full run exposed one remaining old 25-actor expectation in gameplay_check; that fixture was updated to cover 35 actors and the new five-pose layout, then rerun successfully. The retained aggregate report combines the passing full-run suites with that targeted rerun and a final Frostfall rerun that explicitly checks practice with a different saved party.

Frostfall practice cleared through natural travel, four encounters and the Frost King in **163.4 simulated seconds**, with **4,593 / 5,640 HP**, using the four base-stat heroes. The test compares save bytes before and after practice and again after returning to camp. Campaign stages 13–18 all cleared sequentially with hero rank 12 / skill rank 2, including actual boss specials and single-award rewards. Detailed run times are in `docs/qa/v27/frostfall_check.log`.

## Rendered evidence

Fourteen 864 × 1536 PNGs in `previews/v27`, rendered through desktop OpenGL Compatibility on Mesa llvmpipe: camp, campaign, chapter details, Rune Witch training, twelve-hero selection, natural combat in all six winter stages, the Frost King battle, pause and Reduce Motion. The final capture reflects the reviewed scenery and UI. Only the virtual display's unsupported-VSync warning remains; no script/render errors were reported.

## Assets and preservation

`python3 tools/build_assets.py --check` passes for **35 actors, 384 source frames, 24 skill icons, 12 portraits and 21 environment textures**. New art originals, hashes, integer crops and explicit pivots are retained. Every one of the **91 pre-existing image files** is byte-identical to baseline commit `fe4d35a`; see `docs/qa/v27/source_preservation.json`.

`MANIFEST.json` remains the original v20 package inventory. This change supplies the Git project and stills, not a ZIP, export or gameplay video. v20 validation is retained at `docs/art/history/validation_v20.md`.

## Scope

Desktop engine simulation and software-rendered stills were tested. Mobile/Web exports, hardware FPS and long-running device performance were not tested.
