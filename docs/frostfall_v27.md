# Frostfall expansion — v27.1.0

The reference supplies chapter 16, **Frostfall Keep**, its “Break the frozen legion!” objective, a frozen castle beneath the aurora, the four winter heroes and their eight skill names. The surrounding five stages complete a six-stage northern chapter, extending the existing twelve-stage campaign.

## Heroes and skills

Base hero levels/HP/MP follow the reference cards: Dragoon 25/1680/120, Rune Witch 24/1240/260, Bard 23/1420/200, Trapper 23/1300/150. The displayed party HP is calculated from the actual four heroes. Upgrades use the existing progression rules.

| Skill | Base behavior | MP / cooldown |
|---|---|---|
| Glacier Thrust | 205 damage to the target; 85 splash within 150 units | 24 / 7s |
| Sky Vault | Advance to the target, strike for 245 and evade for 1.6s | 32 / 11s |
| Frost Sigil | 120 area damage; root for 2.2s (0.8s on bosses) | 30 / 9s |
| Hex Burst | 180 area damage; stun for 1.25s (0.45s on bosses) | 42 / 12s |
| Healing Hymn | Heal or revive each ally for 165; 24-HP regeneration ticks for 4s | 32 / 9s |
| Valor Anthem | Living allies gain +25% basic attack damage for 6s; skill power scales the bonus | 36 / 14s |
| Piercing Bolt | Three projectiles, up to three nearest enemies, 150 damage each | 24 / 7s |
| Frost Snare | 90 area damage; root for 3s (0.8s on bosses) | 30 / 11s |

All damage/healing amounts scale with existing hero and skill upgrades. Casts pay MP/cooldown once, resolve on the existing release event, and reselect a valid target if the original target died. Healing and Anthem need no enemy target. Auto prioritizes healing/revival, then applies Anthem during combat. Buffs expire without altering permanent attack stats. Pause freezes timers; ×2 advances the simulation; Reduce Motion also stops drifting snow.

## Campaign and practice

New enemy types are snow yeti, ice wraith, frost drake, snow wolf and ice slime. The Frost King has a separate giant monarch sheet. Each stage has explicit encounter waves, route length, a boss, first-clear/replay rewards and the existing three-star scoring. Boss moves include a pounce, shard volleys, a ward with roots, glacial cleaves, avalanche and an enraged double volley. Their existing 40% enrage trigger and warning system remain active.

All heroes are available in the picker; the northern campaign unlocks after chapter 12. Camp's **TRY FROSTFALL** launches chapter 16 with the winter party's base stats. Practice never changes the selected party, wallet, options, stars or save bytes. It follows the complete route and four encounters before the Frost King; it does not bypass combat. The normal stage 1 trial is still accessible from camp.

## Artwork and animation

The original four generated atlases remain preserved in `art_source/frostfall`, with their source hashes. The refinement adds individual transparent sheets in `refined_heroes/` and `refined_enemies/`. Each of the ten winter actors has sixteen authored poses: two idle, four walking, attack windup/impact/recovery, cast windup/impact, hurt, falling, down, victory and special windup. The existing `actions16` map uses the cast impact for special release. The catalog records reviewed integer crops, explicit ground pivots and SHA-256 source metadata. The project now contains 494 source frames across 35 actors; earlier actors retain their original sheets.

`scripts/frostfall_motion.gd` adds restrained, foot-anchored breathing, walk weight, floating creature lift and attack anticipation/recovery. Hurt, falling and revival have short settling transforms. Dragoon's Sky Vault follows a visible arc toward the predicted landing during its existing windup, then lands at the logical position committed by the unchanged release event. Render sampling never advances combat or changes actor state. Reduced motion disables decorative transforms while keeping the authored action poses.

The eight skill icons and four portraits remain the original reproducible catalog crops. Six separate 1536 × 1024 panoramas now distinguish the mountain approach, frozen causeway, forest shrine, keep, summit and throne courtyard. A dedicated 2172 × 724 snow road preserves its proportions, blending into the distant snow. Transparent foreground crystals pass faster than the road; bounded landmark drift keeps the background covered without repeating the castle. Fifty-four deterministic snow flecks in two depths follow the battle clock and freeze under Reduce Motion. Texture sampling remains nearest. New originals and source metadata are in `art_source/frostfall/refined_environment/`; `build_assets.py` reproduces the runtime environment mappings and crops.

The old application's name is intentionally retained to keep existing saves discoverable. No schema bump is necessary: the loader validates and pads the original arrays while preserving their entries. The old asset bytes, earlier campaign data and Stage 1 reaction implementation are retained.

## Reproduction

```sh
python3 tools/build_assets.py --check
python3 tools/run_checks.py --godot /absolute/path/to/godot --suite frostfall_check --suite frostfall_motion_check --suite frostfall_world_check --output docs/qa/v27_refined
```

For full regression, omit all `--suite` selections. For desktop stills, run Godot with `--script res://tools/capture_frostfall_refined.gd` on a graphical display and point `XDG_DATA_HOME`, `XDG_CONFIG_HOME` and `XDG_CACHE_HOME` to temporary directories. Refined logs and PNGs use `docs/qa/v27_refined` and `previews/v27_refined`; the original v27 directories remain historical evidence. The capture tool includes live game screens, actor pose contact sheets and stage scroll views. See `VALIDATION.md` for executed checks. No mobile/Web exports or hardware performance claim is made.
