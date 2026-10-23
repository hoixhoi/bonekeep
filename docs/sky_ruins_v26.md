# v26 — Sky Ruins implementation

The user requested implementation of the Sky Ruins plan after creating `v26`.
The branch starts at v25 commit
`e08eabfed66be7ac6560226edcd9825a1ea02fe3`; its planning commit is
`9278311dc56f9f0015a81c445a6de5ced0881750`. Earlier stages and IDs remain stable.

## Content and progression

`scripts/sky_ruins_content.gd` owns the six appended stages, authored encounters,
roads, boss definitions and four hero base-stat sets.

| Stage | Name | Waves | Road | Boss HP | First-clear coins / gems |
|---|---|---:|---:|---:|---:|
| 19 | Cloudstep Approach | 3 | 3400 | 11800 | 3000 / 42 |
| 20 | Harpy Aerie | 3 | 3650 | 12600 | 3250 / 44 |
| 21 | Astral Observatory | 4 | 3900 | 13500 | 3500 / 46 |
| 22 | Gale Bridge | 4 | 4250 | 14600 | 3800 / 48 |
| 23 | Aegis Foundry | 4 | 4650 | 15800 | 4200 / 50 |
| 24 | Sky Ruins | 5 | 5100 | 18200 | 4800 / 60 |

Stage 19 opens after stage 18. The original completion, star and replay-reward
rules apply. New heroes are available immediately in the roster and may join
earlier stages; fresh saves still start at stage 1.

## Heroes and abilities

| ID | Hero | Base level | HP | MP | Basic damage |
|---|---|---:|---:|---:|---:|
| 12 | Valkyrie | 21 | 764 | 120 | 42 |
| 13 | Monk | 20 | 828 | 100 | 44 |
| 14 | Alchemist | 20 | 660 | 152 | 31 |
| 15 | Sniper | 19 | 716 | 128 | 43 |

Levels, HP and MP follow the reference cards. Attack values and encounter
balance are authored independently. The screenshot's chapter number is not
used to overwrite an existing stage.

| Skill ID | Ability | Base behavior before permanent power bonuses |
|---|---|---|
| 24 | Sky Pierce | One 185-damage spear projectile; 28 MP, 8s cooldown |
| 25 | Aegis Wing | Existing Sidestep charge, party dodge and Perfect rules, with a wing effect |
| 26 | Meteor Fist | 165 damage to the target and 85 to other enemies within 155 pixels; 24 MP, 7s |
| 27 | Chi Guard | Existing Guard charge, mitigation and Perfect rules, with a golden chi effect |
| 28 | Acid Flask | Projectile impact for 125 damage, 70 splash within 150 pixels, then three 20-damage acid ticks at one-second intervals; 30 MP, 9s |
| 29 | Elixir Mist | Existing Recover/revive and recent-loss bonus, plus four 22-HP healing ticks at one-second intervals |
| 30 | Piercing Shot | 205 projectile damage, plus 115 to enemies up to 280 pixels behind the target within 65 pixels of its firing line; 32 MP, 9s |
| 31 | Suppress Fire | Existing Disrupt timing, interrupt and 45 base damage, with rifle bursts |

The left skill is logical slot 0, the right response slot 1. Responses map to
Sidestep, Guard, Recover and Disrupt respectively. Ordinary skills use MP and
cooldowns; responses use the existing two-charge role system. Guard and dodge
timing stay fixed. Damage/healing use the source skill's saved power.

Actual action releases and projectile impacts own damage and healing. Acid
refreshes one bounded three-tick effect rather than stacking timers. Elixir
uses its own bounded four-tick state so mixed parties retain Druid regeneration
behavior. Pausing freezes both effects and target death stops further ticks.
The existing Auto controller selects responses by party identity and visible
windups; it remains capable of missing threats.

## Encounters and presentation

The ordinary enemy roster appends indices 16–20: gargoyle, harpy, arcane eye,
whirlwind and brass automaton. Gargoyles/automatons use blockable specials;
harpies/whirlwinds use dodgeable specials; arcane eyes use interruptible specials.
The lightning dragon is a dedicated final-boss actor.

- Gravemantle releases a stone shockwave.
- Aella dives toward the farthest living ally.
- The Astral Witness launches arcane bolts.
- Zephyr releases a party-wide gale.
- Aegis combines a close-range hammer attack with rear-line energy fire.
- Vaelthrax releases lightning breath; enrage strengthens its barrage.

Bosses use the shared 40% enrage threshold, campaign attack clock and response
telegraphs. Direct and launched damage retain the existing protection/recovery
hooks. Earlier source values, fixed Stage 1 cycle, wolf effects, recoil,
landing/rise/travel, pause, ×2 and Reduce Motion remain in place.

## Menus, saves and assets

Campaign and training have four region tabs. The party picker has two pages of
eight heroes; the second page contains Inferno and Sky Ruins. Long centered
labels shrink to fit their cards. Sky Ruins has explicit scenery routing,
including training and campaign previews.

Save schema remains 4 and the application name/data directory remain unchanged.
Loading pads arrays to 16 hero ranks, 32 skill ranks and 24 stage results with
zero defaults. Existing wallet, party, ranks, options and results are retained.

New raw artwork lives in `art_source/sky_ruins`. The catalog registers ten
new sixteen-pose actors, four portraits, eight icons and seven environment
textures. `tools/build_sky_ruins_assets.py` reproduces its crops and catalog
entries; `tools/build_assets.py` regenerates runtime maps. Existing source
artwork is preserved. See [art notes](art/sky_ruins_v26.md).

## Verification tools

`sky_ruins_v26_check.gd` checks save migration, selection, input, ordinary
skills, responses and full journeys. `preview_sky_ruins_v26.gd` provides
an isolated interactive review profile. `capture_sky_ruins_v26.gd` creates
controlled Compatibility stills; it does not record a playthrough.

Actual results and limitations are in [VALIDATION.md](../VALIDATION.md).
The prior v25 README, handoff and validation are archived in `docs/art/history`.
No audio, gameplay video, exported build or ZIP is part of this change;
`MANIFEST.json` continues to inventory the original v20 package.
