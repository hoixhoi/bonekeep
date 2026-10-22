# BONEKEEP — v25.0.0 · Inferno Bastion

Six Inferno campaign stages and four new heroes extend the v24 reaction battler
using the attached gameplay reference. The campaign now has **18 stages, 12
heroes and 24 skill slots**. New scenes feature a burning fortress, lava falls,
broken basalt platforms, fire drakes, flame imps, molten slimes and lava hounds.

## Play

Open the root `project.godot` in **Godot 4.7.2**, Compatibility renderer, and press
F5. In **Heroes → Inferno**, select Samurai, Frost Mage, Priest or Beast Tamer,
then use **Choose your party** to assign any four of the twelve heroes.

**Campaign → Inferno 13–18** opens the new regional page. Ashen Approach unlocks
after Crystal Heart (stage 12); subsequent stages unlock in order. New heroes can
also join any earlier unlocked stage. Existing saves retain their wallet,
upgrades, party, options and stars. New upgrade and stage slots start at zero.

For immediate interactive review of all six stages with a trained Inferno party:

```sh
godot --path . --script res://tools/preview_inferno_v25.gd
```

The preview uses `inferno_v25_preview.cfg`, separate from player progress. It
starts on the Inferno campaign page with rank-12 heroes and rank-3 skills.

## New heroes

| Hero | Left skill (MP / cooldown) | Right response (two charges) |
|---|---|---|
| Samurai | Blade Storm: nearby area damage (28 / 8s) | Guard Stance: timed party protection; Perfect blocks damage |
| Frost Mage | Ice Lance: projectile damage and root (38 / 9s) | Blizzard: Disrupt plus a short frost root |
| Priest | Holy Light: heal all living allies (40 / 12s) | Sanctuary: Recover/revive the weakest ally and add a shield |
| Beast Tamer | Whip Lash: damage and root (26 / 7s) | Summon Fang: timed party dodge with a spirit-wolf counter on success |

Right responses keep the v24 charge times: Guard 11s, Disrupt 11s, Recover 12s,
Sidestep 10s. Damage, healing and Sanctuary's shield use permanent skill power;
Guard and dodge timing remain fixed. Summon Fang's counter also benefits from
skill power. A summon is a temporary effect/projectile, not a fifth party member.

Heroes automatically walk, attack and select targets. Keyboard pairs 1/2, 3/4,
5/6 and 7/8 follow party slots; even keys operate the right response. Watch
**PREPARE → NOW**, then the actual **SUCCESS** result. Auto/A, ×2/F and pause via
Space/Esc retain their behavior. Reduce Motion remains available in Options.

## New region

| Stage | Route | Final boss |
|---|---|---|
| 13 | Ashen Approach | Pyreclaw, the Firebrand |
| 14 | Ember Gorge | Vark, the Ashen Fang |
| 15 | Cinderbridge | Cindervex, the Winged Pyre |
| 16 | Charred Sanctum | The Molten Heart |
| 17 | Demon Gate | Kharon, the Gate Warden |
| 18 | Inferno Bastion | Azhgor, the Infernal Tyrant |

Each route has authored waves, a scrolling environment, a telegraphed boss
payload, progression rewards and a normal campaign result. The gate warden and
final tyrant share a new demon silhouette with different scale, tint, stats and
payload. Earlier stages, hero IDs and source art remain in place.

The screenshot's chapter number and displayed values are visual reference
material; Inferno is appended after the existing twelve stages. New hero base
HP/MP and levels follow its cards; encounter values are independently authored.

## Development and verification

```sh
python3 tools/run_checks.py --godot /absolute/path/to/godot --output docs/qa/v25
python3 tools/build_assets.py --check
```

The runner executes sixteen suites with isolated saves, including old campaign,
reaction/animation, boss/wolf presentation, and new Inferno checks. See
[VALIDATION.md](VALIDATION.md) for actual results and limits. Rendered stills are
in [previews/v25](previews/v25); the capture tool is
`tools/capture_inferno_v25.gd` and needs a graphical display. Captures are
controlled renderer fixtures, not gameplay recordings.

`assets/catalog.json` owns the asset mapping. New raw images are preserved under
`art_source/inferno`; [art notes](docs/art/inferno_v25.md) describe reproducible
crops, pose maps and provenance. Keep generated `.godot`/`.import` caches, local
saves and builds out of Git. This release does not create a ZIP; `MANIFEST.json`
still inventories the original v20 package.

See [v25 implementation notes](docs/inferno_bastion_v25.md) and
[CROSS_AI_HANDOFF.md](CROSS_AI_HANDOFF.md). Prior combat contracts remain in
[the v24 notes](docs/campaign_reactions_v24.md), with archived handoffs and
validation under `docs/art/history/`. Desktop checks do not establish mobile/Web
performance or unupgraded campaign balance.
