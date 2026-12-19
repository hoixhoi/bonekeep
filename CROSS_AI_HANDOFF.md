# BONEKEEP v27.2.0 handoff

The corrected `v27` merges v26 (`19a412ed`) with the published Frostfall work
(`8fb13c4`). Both histories are retained. The earlier v27 releases started from
the v20 import and omitted v26; this correction restores that complete lineage.
See `docs/v27_v26_integration.md` for the ID and save contract.

## Runtime and IDs

Preserve all existing content and IDs from v26: v21 Boss effects, v23 wolf fire
and 3D awakening, v24 campaign reaction combat, v25 Inferno stages 13–18 and
heroes, and v26 Sky Ruins stages 19–24 and heroes. The shared campaign controller
runs all thirty stages. Existing Boss cycles, source values, 40% enrage, automatic
targeting, warning/success feedback, doubled actual retreat and movement from
landing positions remain authoritative.

`scripts/frostfall_data.gd` appends hero IDs **16–19**, skill IDs **32–39**,
stage IDs **24–29**, and enemy IDs **21–25**. Displayed Frostfall chapters are
25–30; Frostfall Keep is chapter 28. The campaign now has twenty heroes, forty
skill slots and thirty stage results. Five menu/training regions and a three-page
party picker expose all content.

Existing heroes 0–15 retain their right-side, charge-based responses. Frostfall
heroes retain both original MP/cooldown skills and their release effects: spear
splash, Sky Vault, frost root, Hex stun, healing/revival/regeneration, Valor attack
bonus, multi-target bolts and Frost Snare. Right-column winter skills keep their
names and mechanics. Mixed parties retain the response roles of existing heroes.

Camp's TRY FROSTFALL starts stage index 27 with the four winter heroes at base
stats. Practice follows the complete route and Boss fight, grants no rewards,
and leaves player party, wallet, upgrades, options, stars and save bytes intact.
The original Stage 1 reaction trial remains a separate regression fixture.

## Saves

Schema remains **4**; application name remains `Small Heroes - Crystal Caverns`
to retain the user directory. Loading v26 data preserves its sixteen hero ranks,
thirty-two skill ranks, twenty-four stage results, selected party and preferences,
then pads the new Frostfall slots with zero.

Only schema-4 saves with exact release `27.0.0` or `27.1.0` use the published-v27
migration: winter hero/rank IDs 8–11 move to 16–19, skill/rank IDs 16–23 to
32–39, and stage results 12–17 to 24–29. Original first-eight heroes, first-sixteen
skills and first-twelve stages retain their entries. Wallet and preferences are
preserved. This migration cannot reconstruct v26 entries already overwritten or
truncated by an earlier v27 save.

## Assets and presentation

The combined catalog contains **54 visual actors, 972 source poses, 40 skill
icons, 20 portraits and 43 environment textures**. All v26 mappings remain;
Frostfall assets append. `assets/catalog.json` is authoritative. Generate
`animation_data.gd`, `ui_assets.gd` and `environment_assets.gd` through
`tools/build_assets.py`; do not edit generated maps by hand.

Original and refined Frostfall sources remain under `art_source/frostfall/`,
including `refined_heroes/`, `refined_enemies/` and `refined_environment/`, with
SHA-256 metadata. All actors now use derived `actions18` atlases with explicit
integer cells, isolated crops and foot pivots. Original sheets and pose mappings
remain preserved; see [the display repair notes](docs/art/animation_repairs.md).
`preview_bounds` fits menu silhouettes without shrinking
for transparent animation gutters. Portrait/icon pixels retain their mappings.

`scripts/frostfall_motion.gd` supplies pure winter render transforms, including
Sky Vault's arc; the release event still owns logical movement and damage.
Winter environment routing begins at stage index 24, after Inferno and Sky Ruins.
Six 1536 × 1024 panoramas, the 2172 × 724 road, foreground depth and 54 snow
particles retain their aspect ratios and clipping. Pause/×2 use the existing
clock; Reduce Motion disables decorative transforms and freezes snow.

## Verification and delivery

Run `tools/build_assets.py --check` and `tools/run_checks.py` with output
`docs/qa/v27_corrected`. Retain the earlier suites alongside Frostfall and save
integration checks. `tools/capture_v27_corrected.gd` creates combined-region,
combat and practice stills under `previews/v27_corrected`, using a temporary XDG
profile and a graphical display. See `VALIDATION.md` for actual executed results;
do not infer mobile/Web exports or hardware performance from desktop checks.

Original `docs/qa/v27`, `docs/qa/v27_refined` and their previews remain historical
records of the published pre-correction work. Earlier v21–v26 QA and source art
are retained with the merge. Keep Godot `.uid` files; exclude caches, player saves,
recordings and builds. `MANIFEST.json` remains the original v20 inventory. The
user authorized correction and push on the existing v27 branch.
