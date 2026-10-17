# BONEKEEP v24.0.0 handoff

The user requested adoption of TEST STAGE into the normal stages. All twelve
unlocked campaign routes now instantiate `scenes/campaign_battle.tscn`, which
uses `reaction_battle.gd` with `campaign_mode = true`. Camp/Campaign no longer
offer a TEST STAGE route. The trial and legacy battle scenes remain regression
fixtures. See `docs/campaign_reactions_v24.md` for the integration contract.

The v23 wolf animation/fire implementation is retained. Its previous handoff is
preserved verbatim in `docs/art/history/handoff_v23.md`; the visual reference
provenance and architecture remain in `docs/wolf_presentation_v23.md`.

## Campaign state and controls

- Campaign reset calls the base controller to load the saved four-of-eight
  party, hero stats, permanent skill ranks, stage route, authored waves and
  enemy roster. Fixed trial heroes/stats/three teaching waves apply only when
  `campaign_mode` is false. Campaign uses saved Auto/default speed and the
  existing damage-display/Reduce Motion preferences.
- Campaign `_save_progress` delegates to the base implementation to persist
  Auto/speed as well as wallet/progress; the ready briefing supports pause and
  returning to Camp before starting the journey.
- `reaction_rules.gd` owns per-identity response roles and logical skill slots.
  Warrior/Paladin provide Guard, Wizard/Gunner Disrupt, Cleric/Druid Recover,
  and Ranger/Rogue Sidestep. Cleric and Ranger use logical slot 0 as before;
  all other responses use slot 1. Original skill IDs and upgrade/save arrays
  are preserved. This deliberately replaces one normal skill per hero with
  the assigned response behavior.
- Every displayed right button is the response, including in the Heroes page;
  keyboard/touch input and prompt key labels share the same mapping. Even keys
  2/4/6/8 follow party position rather than hero identity. The left skill retains
  its existing MP/cooldown behavior. Response skills use two charges and the
  role's recharge time; Disrupt/Recover use saved skill-power multipliers.
  Guard/Sidestep keep fixed timing and show no power bonus in training.
- Prompts/Auto find a living provider from the actual party. Compatible
  block/dodge alternatives can be selected when the preferred role is absent
  or unavailable. Missing roles show an unavailable cue without remapping the
  saved party. Auto responds to visible windups and deliberately misses every
  fourth threat; it is not a guaranteed-clear mode.
- Normal results continue through the existing menu completion signal,
  first-clear/replay rewards, stars and unlock progression. Save schema remains
  unchanged; no test fixture writes a replacement party into player progress.

## Combat scope

This release changes campaign special-attack timing, response skills and combat
outcomes. It retains source HP/basic-attack damage, boss skins, roads, wave
counts/composition, progression and reward rules. It does not claim unchanged
campaign balance.

- Ordinary enemies gain response specials from `Rules.ENEMY_MOVES`: orc,
  skeleton and golem use Slam; goblin/slime Rend; wolf/bat Pounce;
  necromancer/mushroom/wraith Howl. Shared threat arbitration permits one
  visible unreleased windup at a time.
- Stage 1 Fenfang retains the trial's fixed Slam → Howl → Pounce → Rend cycle,
  using campaign HP/damage and the authored Stage 1 waves/road. Its specials
  and ordinary-enemy specials scale from source damage:
  `enemy.damage * move.damage / 82 * 1.8`, multiplied by 1.12 while enraged,
  then by the response mitigation and rounded. Trial fixed damage remains
  confined to the regression mode.
- Later bosses use `Rules.BOSS_MOVES` to choose telegraph/response semantics:
  Slam for stages 2/3/7, Pounce for stage 10, Howl for stages 4/5/6/8/9/11/12.
  They retain `battle.gd::_boss_special` payloads: cleaves, shards, projectiles,
  roots, dive displacement/stun, wards/tethers and the Regent's two phases.
  Their special cooldown stays 9.5 seconds and the campaign enrage attack-rate
  multiplier stays 0.82 below 40% HP. Stage 1 follows the fixed-cycle response
  cooldowns instead. Enraged response windups/recoveries use the existing
  reaction multipliers.
- Disrupt cancels interruptible Howl payloads before release; Guard mitigates
  blockable Slam and Sidestep avoids dodgeable Pounce. Response protection is
  captured into launched projectile damage so it survives flight time. The
  old payload retains its own damage coefficients; the Stage 1 scaling formula
  is not applied again to later bosses.
- The base `_projectile_hit` hook lets the reaction controller restore the
  originating boss-threat context on impact. Real direct/projectile HP loss
  records the recent-loss recovery window, and unprotected boss-special hits
  trigger actual-position failed recoil. Wound ticks do not overwrite that
  recovery bookkeeping.
- Actual-position recoil/rise/travel, response success feedback, Perfect holds
  and existing 3D response/Boss presentation now run in normal campaign combat.
  Wolf motion/fire/awakening still follows wolf identity; other boss skins do
  not receive wolf art. Pause, x2 and Reduce Motion keep the existing clocks.
- `wolf_fx_owner` ties the shared attack fire to its current wolf. Another
  wolf's death/interruption cannot clear that windup/release; ownership resets
  with the encounter lifecycle. No per-enemy render target is added.

## Verification and artifacts

Run the full suite and asset consistency check with:

```sh
python3 tools/run_checks.py --godot /absolute/path/to/godot --output docs/qa/v24
python3 tools/build_assets.py --check
```

Omitting `--suite` runs all fifteen suites, including the legacy campaign and
trial regressions plus `campaign_reactions_v24_check`. The new checks cover
source stage data, reordered eight-hero identities, keyboard/touch mappings,
upgraded values, all boss payloads, missing roles, projectile protection,
normal menu routing and result persistence. Full-stage Auto smoke runs use
permanent upgrades and establish integration/completion for those configurations;
they do not establish unupgraded balance. See `VALIDATION.md` and `docs/qa/v24`
for the executed results and limits.

Seven actual Compatibility PNGs under `previews/v24` cover reordered new-hero
briefing, the Stage 2 mixed wave, Shardbreaker warning/Perfect Guard, the Regent's
intro/enrage and a real victory transition through the menu's three-star reward
handler. `capture_results.json` records fixture purpose and camera/position
restoration; `docs/qa/v24/render_capture.log` records the llvmpipe render run.
`tools/capture_campaign_reactions_v24.gd` reproduces these deterministic fixtures
with a graphical display and isolated user profile. These are renderer fixtures,
not full-playthrough captures or device performance measurements.

No new source art, catalog changes, audio, gameplay recordings, exported builds
or ZIP package are part of v24. `MANIFEST.json` still inventories the original
v20 ZIP. Existing v23 captures are historical rendering evidence. Use Godot
4.7.2 Compatibility; no mobile/Web validation is claimed.
