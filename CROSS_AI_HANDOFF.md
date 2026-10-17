# BONEKEEP v25.0.0 handoff

v25 adds the Inferno expansion requested from the supplied gameplay screenshot.
It is based on the latest v24 campaign integration, not the workspace's initial
v20 import. See `docs/inferno_bastion_v25.md` for the implementation contract,
`README.md` for playing/reviewing, and `VALIDATION.md` for executed checks.

## Runtime

- `inferno_content.gd` appends six stages (13–18), authored waves, six boss
  definitions/roads and base data for Samurai, Frost Mage, Priest and Beast Tamer.
- Progress expands to twelve heroes, twenty-four skills and eighteen stars;
  existing IDs, values, save schema and application data directory are retained.
  Old saves load new slots as zero. New heroes are available in all stages.
- `battle.gd` implements new ordinary skills, Inferno enemy data and boss
  payloads. Ice Lance and Fang resolve through the projectile system. `fighter.gd`
  treats Samurai/whip skills as physical poses.
- `reaction_rules.gd` appends roles and enemy/boss telegraphs. New right responses
  are Guard Stance/Guard, Blizzard/Disrupt, Sanctuary/Recover and Summon Fang/
  Sidestep. `reaction_battle.gd` adds frost roots, Sanctuary's shield and the
  successful-dodge counter, while retaining actual release/protection timing.
- New response icons/names appear in battle and training. Training has three
  groups of four heroes; party selection pages all twelve. Campaign has three
  groups of six stages. Old targeting, movement and presentation remain active.
- `parallax_world.gd` adds six Inferno backgrounds and a scrolling lava floor.
  The standalone spirit wolf is visual only; its combat counter is a projectile.

## Assets and tools

`assets/catalog.json` owns the original actors plus nine new sixteen-pose actors,
eight new icons, four portraits, seven environment textures and one effect.
New raw generations and SHA-256 records are preserved under `art_source/inferno`.
`docs/art/inferno_v25.md` records the art direction and pose order. Earlier source
and production images are unchanged. New sheets use two walk poses; their
remaining semantic frames match the explicit catalog map.

`tools/build_inferno_assets.py` rebuilds only the new catalog entries/crops from
the preserved source PNGs. Then `tools/build_assets.py` regenerates the three
runtime asset maps; its check now derives hero/skill counts from the catalog.
Do not edit generated maps manually. Keep `.uid` files; `.godot` and `.import`
files are regenerable and excluded from Git.

`tools/preview_inferno_v25.gd` opens an interactive Inferno review profile with
rank-12 new heroes, rank-3 skills and the new region unlocked. Its save filename
is separate from player progress. `capture_inferno_v25.gd` creates controlled
Compatibility PNGs, not video. Both use the actual menu/campaign controller.

## Verification

Run all sixteen suites with `python3 tools/run_checks.py --godot /path/to/godot`.
`inferno_v25_check` verifies migration, new abilities/UI and six complete journeys.
Existing v24 integration checks cover all eighteen stages with an older party.
Older fixture dimensions and catalog counts were extended; the first eight
response mappings remain explicitly checked. See the logs in `docs/qa/v25` and
rendered evidence in `previews/v25` for the actual run and its limits.

Keep all earlier boss cycles, source stats/art, 2x actual retreat, rise/walk from
landing, right responses and automatic targeting. No sound/music or gameplay
recording was requested. No mobile/Web export or performance claim is made.
`MANIFEST.json` remains the original v20 package inventory; v25 is a Git release.
Prior v24 handoff/validation are preserved in `docs/art/history/`.
