# BONEKEEP v26.0.0 handoff

v26 implements the requested Sky Ruins expansion from the attached gameplay
reference. It builds on v25 Inferno Bastion, retaining the v24 campaign reaction
controller and previous presentation. See `docs/sky_ruins_v26.md` for the
mechanics contract and `VALIDATION.md` for executed checks.

## Runtime

- `sky_ruins_content.gd` appends stages 19–24, authored encounters, roads, six
  boss definitions and base stats for Valkyrie, Monk, Alchemist and Sniper.
- Progress expands to sixteen heroes, thirty-two skills and twenty-four stars.
  Previous IDs, wallet, selected party, ranks, stars, options, schema 4 and the
  application data directory are retained; appended slots load as zero.
- New ordinary skills resolve through action release/projectile impact:
  Sky Pierce, Meteor Fist, Acid Flask and Piercing Shot. Acid has one refreshed,
  bounded three-tick state. Elixir healing has an independent four-tick state,
  preserving Druid regeneration in mixed parties.
- Right responses are Aegis Wing/Sidestep, Chi Guard/Guard,
  Elixir Mist/Recover and Suppress Fire/Disrupt. Charges, role timing,
  keyboard/touch mapping, response warnings/success and Auto use existing rules.
- Five ordinary enemy types and the storm-dragon boss have native sprite sheets,
  telegraphed specials and six distinct encounter payloads. Existing boss cycles,
  source values, wolf effects and 40% enrage behavior are retained.
- Menus expose a fourth campaign/training region and sixteen heroes. Two party
  picker pages hold eight heroes each. Sky Ruins routes explicitly select the
  new environment set, including menu previews.
- Preserve automatic targeting, doubled actual retreat, and standing/walking
  from the landing point. Pause, ×2 and Reduce Motion remain supported.

## Assets

`assets/catalog.json` is authoritative. The expansion adds ten sixteen-pose
actors, four portraits, eight skill icons and seven environment textures.
Raw images, provenance and SHA-256 records live under `art_source/sky_ruins`.
Earlier assets remain intact.

Run `tools/build_sky_ruins_assets.py` to reproduce the expansion's catalog
entries/crops, then `tools/build_assets.py` for runtime maps. Do not edit the
generated animation/UI/environment maps by hand. Read
`docs/art/sky_ruins_v26.md` before modifying source crops or pose mappings.
Keep Godot `.uid` files; exclude generated `.godot`/`.import` caches.

## Verification and review

`tools/run_checks.py` runs all seventeen suites using isolated save profiles.
The Sky suite covers v25 migration, UI/input, skill costs/releases, responses,
mixed-party interactions and six complete upgraded journeys with real rewards.
Earlier campaign, Inferno, movement, reaction and boss/wolf tests remain.

`tools/preview_sky_ruins_v26.gd` starts an isolated interactive review profile.
`tools/capture_sky_ruins_v26.gd` creates controlled Compatibility PNG fixtures
in `previews/v26`, not gameplay recordings. Both use the actual campaign/menu.

Check `VALIDATION.md` and `docs/qa/v26` for the actual results and limits.
The prior v25 README, handoff and validation are archived under
`docs/art/history`. Use Godot 4.7.2 Compatibility. Desktop testing does not
establish mobile/Web performance or all-party balance. No audio, gameplay
recording, exported build or ZIP was requested; `MANIFEST.json` remains the
original v20 package inventory.
