# BONEKEEP v27.0.0 handoff

Branch: `v27`, based on `fe4d35a` (the imported v20.0.0-test1 project). The user requested direct implementation of new stages and heroes from a Frostfall Keep gameplay reference. There were no v21–v26 commits in this checkout.

`scripts/frostfall_data.gd` supplies additive hero IDs 8–11, skill IDs 16–23, enemy IDs 12–16, stage IDs 12–17, encounter compositions and boss data. Chapter 16 is Frostfall Keep. `battle.gd` handles the new skills, boss specials, Valor attack bonus and isolated practice runs. `menus.gd` provides three chapter tabs, all twelve hero selectors, an expanded party picker and the camp practice entry.

Practice uses the four winter heroes at fixed base stats. It never changes Progress, grants kill/clear rewards, or writes a save, including when leaving, pausing or closing the application. Normal winter campaign runs use the saved party/upgrades and the existing reward path. The scene tree test loads `battle.gd` after the Progress autoload is available; preloading it in a standalone SceneTree script does not resolve the autoload.

Save schema remains 4 and application name remains `Small Heroes - Crystal Caverns` to retain the user directory. Legacy arrays are padded to 12/24/18; IDs of existing heroes, skills and stages are unchanged. v20 handoff and validation are preserved in `docs/art/history`.

New generated source atlases: `art_source/frostfall/{party,legion,landscapes,skills}.png`. Source hashes, explicit integer crops and foot anchors are recorded in the catalog and `art_source/frostfall/sources.json`. Runtime party/legion sheets are exact source copies. The five-pose winter layout deliberately reuses semantic windup/recovery poses; it does not claim sixteen unique animation frames. The source images and original game art must be preserved.

Regenerate `animation_data.gd`, `ui_assets.gd`, `environment_assets.gd` and UI/environment crops through `tools/build_assets.py`. Do not edit generated mappings. All old PNGs remain byte-identical to the imported baseline. `previews/v27` contains actual desktop Compatibility renders, including naturally simulated combat and the Frost King fight.

Relevant checks: `frostfall_check`, `animation_check`, `campaign_check`, `crystal_check` and the existing reaction/boss/travel suites. See `VALIDATION.md` and `docs/qa/v27` for exact results. The test runner isolates saves; captures also require an isolated XDG profile and a graphical display.

Preserve the original first-stage reaction rules, fixed Boss cycles, response-right layout, warning/success feedback, doubled retreat, actual landing positions and v19/v20 effects. No music, sound, video, export, remote push or ZIP was requested. MANIFEST remains the original package inventory.
