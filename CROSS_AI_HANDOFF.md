# BONEKEEP v27.1.0 handoff

Branch: `v27`, based on `fe4d35a` (the imported v20.0.0-test1 project). The user requested direct implementation of new stages and heroes from a Frostfall Keep gameplay reference. There were no v21–v26 commits in this checkout. The follow-up request refines animation and stage graphics on the same branch, following the v27.0.0 implementation at `cd543b1`.

`scripts/frostfall_data.gd` supplies additive hero IDs 8–11, skill IDs 16–23, enemy IDs 12–16, stage IDs 12–17, encounter compositions and boss data. Chapter 16 is Frostfall Keep. `battle.gd` handles the new skills, boss specials, Valor attack bonus and isolated practice runs. `menus.gd` provides three chapter tabs, all twelve hero selectors, an expanded party picker and the camp practice entry.

Practice uses the four winter heroes at fixed base stats. It never changes Progress, grants kill/clear rewards, or writes a save, including when leaving, pausing or closing the application. Normal winter campaign runs use the saved party/upgrades and the existing reward path. The scene tree test loads `battle.gd` after the Progress autoload is available; preloading it in a standalone SceneTree script does not resolve the autoload.

Save schema remains 4 and application name remains `Small Heroes - Crystal Caverns` to retain the user directory. Legacy arrays are padded to 12/24/18; IDs of existing heroes, skills and stages are unchanged. v20 handoff and validation are preserved in `docs/art/history`.

The original `art_source/frostfall/{party,legion,landscapes,skills}.png` atlases remain preserved. Refined character sources are in `art_source/frostfall/refined_heroes/` and `refined_enemies/`; runtime sheets are under the corresponding `assets/characters/*/frostfall_refined/` directories. All ten winter actors use the existing `actions16` semantic layout, bringing the project to 494 source poses across 35 actors. Explicit integer crops, foot pivots and source hashes are authoritative in `assets/catalog.json`. Portraits and skill icons retain their original mappings.

`scripts/frostfall_motion.gd` supplies pure winter-only render transforms for breathing, walking weight, hovering, attack anticipation/recovery, hurt, falling/revival and Sky Vault. `battle.gd` restores the draw transform after each sprite and uses the transformed bounds for selection. Sky Vault previews its existing landing during windup; the unchanged release event still owns damage and logical movement. Reduce Motion disables these decorative transforms. Original actors, combat values, timers and the save schema remain unchanged.

`art_source/frostfall/refined_environment/` preserves six independent 1536 × 1024 panoramas, a 2172 × 724 road and transparent foreground, with runtime counterparts under `assets/environments/frostfall/refined/`. `parallax_world.gd` keeps landmark drift bounded, preserves image proportions and layers the road, foreground and 54 deterministic snow particles. Reduced motion freezes snowfall, and all animation uses the battle clock.

Regenerate `animation_data.gd`, `ui_assets.gd`, `environment_assets.gd` and UI/environment crops through `tools/build_assets.py`. Do not edit generated mappings or replace preserved source art. Refined captures use `tools/capture_frostfall_refined.gd` and `previews/v27_refined`; original v27 evidence remains in `previews/v27` and `docs/qa/v27`.

Relevant checks include `frostfall_motion_check`, `frostfall_world_check`, `frostfall_check`, `animation_check`, the campaign suites and existing reaction/boss/travel suites. Run with `--output docs/qa/v27_refined` to preserve historical logs. See `VALIDATION.md` for actual results and platform coverage. The test runner isolates saves; PNG captures require an isolated XDG profile and a graphical display.

Preserve the original first-stage reaction rules, fixed Boss cycles, response-right layout, warning/success feedback, doubled retreat, actual landing positions and v19/v20 effects. No music, sound, video, export, remote push or ZIP was requested. MANIFEST remains the original package inventory.
