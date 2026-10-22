# v26 — Sky Ruins development plan

Status: original planning record, retained for reference. The user subsequently
requested implementation. See [the implementation contract](sky_ruins_v26.md)
and [validation results](../VALIDATION.md) for the delivered behavior.

Branch `v26` starts from `v25` commit
`e08eabfed66be7ac6560226edcd9825a1ea02fe3` (Inferno Bastion).
That baseline contains 18 stages, 12 heroes and 24 skill slots, including
the v24 campaign reaction integration and the v25 expansion.

## Reference and direction

The user supplied a portrait gameplay screenshot labeled “Ch. 10 Sky Ruins”
with the objective “Hold the floating citadel!”. Use it as the visual and
character reference: sunset clouds, floating ruined citadels, stone platforms
and bridges, blue crystals, navy banners, gold trim, winged enemies and a
lightning dragon. Preserve the game's existing portrait battle layout,
automatic movement/targeting and right-hand response controls.

The screenshot's chapter number is illustrative. Append the new region after
Inferno; do not replace existing stage 10 or renumber earlier content.
Enemy names below are working descriptions inferred from their appearance.

## Proposed campaign

Follow the existing six-stage regional structure. These route names and
encounter assignments are proposals; final waves, stats, rewards and balance
will be authored and tested during implementation.

| Stage | Proposed route | Encounter emphasis |
|---|---|---|
| 19 | Cloudstep Approach | Gargoyles and harpies among ruined platforms |
| 20 | Harpy Aerie | Harpy groups and aerial threats |
| 21 | Astral Observatory | Arcane eyes and floating blue crystals |
| 22 | Gale Bridge | Whirlwinds across broken bridges |
| 23 | Aegis Foundry | Brass automatons and citadel guardians |
| 24 | Sky Ruins | Mixed defenders and a lightning-dragon finale |

Stage 19 should unlock after stage 18; later routes unlock sequentially through
normal campaign results. Existing stages, rewards and unlock history remain.
Each route needs authored waves, a boss encounter, road data and its own scenery.

## Heroes and skills from the reference

Append hero IDs 12–15 and skill IDs 24–31. Existing IDs remain stable.
Reference level/HP/MP values are design inputs, not a claim of final balance.

| Hero ID | Hero | Reference level | Reference HP / MP | Left skill (ID) | Right response (ID) |
|---|---|---:|---|---|---|
| 12 | Valkyrie | 21 | 764 / 120 | Sky Pierce (24) | Aegis Wing (25) |
| 13 | Monk | 20 | 828 / 100 | Meteor Fist (26) | Chi Guard (27) |
| 14 | Alchemist | 20 | 660 / 152 | Acid Flask (28) | Elixir Mist (29) |
| 15 | Sniper | 19 | 716 / 128 | Piercing Shot (30) | Suppress Fire (31) |

Proposed ordinary skills: a spear projectile, a close-range fist strike,
an acid flask impact, and a piercing rifle shot. Proposed response mapping:
Aegis Wing provides Sidestep protection, Chi Guard provides Guard,
Elixir Mist provides Recover/revive, and Suppress Fire provides Disrupt.
This gives the pictured party all four existing response roles. Final extra
effects and costs must follow real action-release/impact events and be verified.

The new heroes should be selectable alongside earlier heroes. Party composition,
permanent upgrades, manual input and Auto must work through the normal campaign.
Retain the established charge, timing, warning and success-feedback contracts.

## Implementation work

1. Add `scripts/sky_ruins_content.gd` following `inferno_content.gd`:
   stage definitions, waves, road/boss data and new hero base stats.
2. Extend `scripts/progress.gd` to 24 stages, 16 heroes and 32 skills.
   Pad existing save arrays with zero defaults; preserve schema 4, save location,
   wallet, party, ranks, options and prior stars.
3. Integrate new actors and skills in `battle.gd`, `fighter.gd`,
   `reaction_rules.gd` and `reaction_battle.gd`. Keep response identity
   mappings correct for reordered and mixed parties, including missing roles.
   Preserve previous hero behavior and boss timing outside this expansion.
4. Extend `road_stage.gd` and `parallax_world.gd` with explicit Sky Ruins
   routing, without falling through to cave or Inferno data.
5. Extend `menus.gd` with a fourth campaign/training region and all sixteen
   heroes in party selection. Check long skill names and narrow portrait layouts.
6. Add new source art and catalog entries through the existing asset workflow.
   Regenerate derived asset maps with `tools/build_assets.py`.
7. Add an isolated-save preview and expansion checks. Update release metadata,
   README, handoff and validation only when the implementation is deliverable.

## Asset work

Create dedicated transparent animation sheets for the four heroes, gargoyle,
harpy, arcane eye, whirlwind, brass automaton and lightning dragon. Use the
existing sixteen-pose conventions and explicit semantic mappings; keep wings,
weapons and flight anchors within their intended bounds. A still screenshot
does not supply the animation frames.

Add four portraits, eight skill icons and six coherent environment variants
with appropriate scrolling floor/layers. Preserve new raw sources, hashes,
integer crops and provenance under `art_source/sky_ruins` and
`docs/art/sky_ruins_v26.md`. `assets/catalog.json` remains authoritative;
do not edit the generated animation, UI or environment maps manually.
Preserve all earlier source and production art.

## Completion checks

- Verify a real v25 save keeps its existing 12 hero ranks, 24 skill ranks,
  18 stage results, wallet, selected party and options after padding to 16/32/24.
  Confirm fresh-save locks and progression from stage 18 to stage 19.
- Verify new and mixed parties, training, party selection, keyboard/touch
  mappings, and actual costs, cooldowns, release damage and response outcomes.
- Exercise all six full routes through normal unlocks, boss attacks, rewards,
  replay and save reload; ensure duplicate results cannot duplicate rewards.
- Retain prior campaign, reaction, movement, boss/wolf and Inferno regressions.
- Run `python3 tools/build_assets.py --check` and relevant suites via
  `tools/run_checks.py` with Godot 4.7.2 Compatibility.
- Capture controlled PNGs for menus, all new environments, actual skills and
  boss responses, pause, ×2, Reduce Motion and victory. Report the checks
  actually executed; do not claim mobile/Web performance from desktop stills.

No implementation or runtime validation is claimed by this planning commit.
