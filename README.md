# BONEKEEP — v26.0.0 · Sky Ruins

The Sky Ruins expansion adds six campaign stages and Valkyrie, Monk, Alchemist
and Sniper from the supplied gameplay reference. The game now has **24 stages,
16 heroes and 32 skill slots**, with floating citadels, blue crystals, sunset
clouds, winged guardians and a lightning-dragon finale.

## Play

Open the root `project.godot` in **Godot 4.7.2**, Compatibility renderer, and
press F5. In **Heroes → Sky Ruins**, select a new hero and use **Choose your
party** to assign any four of the sixteen heroes. The party picker's
**Inferno + Sky Ruins** page contains both expansion rosters.

**Campaign → Sky Ruins 19–24** opens the new region. Cloudstep Approach unlocks
after Inferno Bastion (stage 18); subsequent stages unlock in order. New heroes
can join earlier unlocked stages. Existing saves retain their wallet, upgrades,
party, options and stars; appended upgrade and stage slots start at zero.

To review the expansion immediately with a trained party and isolated progress:

```sh
godot --path . --script res://tools/preview_sky_ruins_v26.gd
```

The preview uses `sky_ruins_v26_preview.cfg`, separate from player progress.
See the script for its review party and upgrade configuration.

## New heroes

| Hero | Left skill (MP / cooldown) | Right response (two charges) |
|---|---|---|
| Valkyrie | Sky Pierce: luminous spear projectile (28 / 8s) | Aegis Wing: timed party dodge |
| Monk | Meteor Fist: heavy strike and nearby splash (24 / 7s) | Chi Guard: timed party protection |
| Alchemist | Acid Flask: impact, splash and three acid ticks (30 / 9s) | Elixir Mist: Recover/revive with follow-up healing |
| Sniper | Piercing Shot: rifle projectile that also hits aligned foes behind its target (32 / 9s) | Suppress Fire: interrupt an enemy windup |

Responses keep the existing role timing: Sidestep recharges in 10s, Guard and
Disrupt in 11s, Recover in 12s. Damage and healing use permanent skill power;
Guard and dodge timing remain fixed. Combat effects resolve on actual action
release or projectile impact.

Heroes automatically walk, attack and choose targets. Keyboard pairs 1/2, 3/4,
5/6 and 7/8 follow party slots; even keys activate the right response. Watch
**PREPARE → NOW**, then the actual **SUCCESS** result. Auto/A, ×2/F, pause via
Space/Esc and Reduce Motion retain their existing behavior.

## New region

| Stage | Route | Boss |
|---|---|---|
| 19 | Cloudstep Approach | Gravemantle, the Stone Wing |
| 20 | Harpy Aerie | Aella, the Aerie Queen |
| 21 | Astral Observatory | The Astral Witness |
| 22 | Gale Bridge | Zephyr, the Unbound Gale |
| 23 | Aegis Foundry | Aegis, the Citadel Warden |
| 24 | Sky Ruins | Vaelthrax, the Storm Crown |

Each route has authored waves, scenery, a telegraphed boss encounter and normal
campaign rewards. The screenshot's “Ch. 10” is a visual reference; Sky Ruins
appends after Inferno without renumbering earlier content. New hero base levels,
HP and MP follow the screenshot cards; encounter values are independently authored.

## Development and verification

```sh
python3 tools/run_checks.py --godot /absolute/path/to/godot --output docs/qa/v26
python3 tools/build_assets.py --check
```

Open the project once to import assets before CLI checks on a fresh checkout.
The runner uses isolated saves and includes earlier campaign, reaction,
animation, boss/wolf and Inferno checks alongside Sky Ruins. See
[VALIDATION.md](VALIDATION.md) for executed results and limits.

`tools/capture_sky_ruins_v26.gd` creates controlled Compatibility PNG fixtures
under `previews/v26`; it requires a graphical display. The interactive preview
also requires a display. Neither tool records gameplay video.

`assets/catalog.json` owns the asset mapping. New raw images are preserved
under `art_source/sky_ruins`; [art notes](docs/art/sky_ruins_v26.md) describe
crops, pose maps and provenance. Earlier art remains in place. Keep generated
`.godot`/`.import` caches, player saves and builds out of Git.

See [implementation notes](docs/sky_ruins_v26.md) and
[CROSS_AI_HANDOFF.md](CROSS_AI_HANDOFF.md). Prior handoffs and validation are
under `docs/art/history/`. `MANIFEST.json` continues to describe the original
v20 ZIP; this is a Git release. Desktop checks do not establish mobile/Web
performance or balance for every party and upgrade combination.
