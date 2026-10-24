# v24 — reaction combat in normal campaign stages

v24.0.0 adopts the TEST STAGE response system in all twelve normal stages. The
normal route uses the player's saved party, upgrades and options, each stage's
authored journey and enemies, and the existing completion/reward flow. Special
attacks and one skill per hero now use the reaction system, so campaign timing
and balance change.

## Entry points and state

`scripts/menus.gd::start_stage` instantiates
`scenes/campaign_battle.tscn`, which explicitly sets `campaign_mode = true` on
`scripts/reaction_battle.gd`. Use CONTINUE CAMPAIGN at Camp (REPLAY FINAL STAGE
after completing the campaign), or choose an unlocked stage in Campaign, then
ENTER BATTLE → START JOURNEY. Normal menus have no TEST STAGE
button or stage-specific trial shortcut.

Campaign reset first uses `battle.gd` to obtain the actual four selected heroes,
permanent hero/skill upgrades, stage road length, encounter markers and authored
wave count. It adds response state without replacing those campaign values.
Saved Auto, default speed, damage display and Reduce Motion remain in effect.
Campaign saves delegate to the base save method, retaining in-run Auto/speed
changes. The ready briefing supports pause and returning to Camp.
Stars, first-clear/replay rewards and stage unlocks use the existing menu result
handler and `Progress.complete_stage`. The save schema and sixteen logical skill
IDs remain unchanged.

`scenes/reaction_test.tscn` retains the original trial fixture with
`campaign_mode = false`: four original heroes, fixed stats, three teaching
encounters, fixed special damage and a 4,200 HP Fenfang. `scenes/main.tscn` keeps
the legacy controller used by source-data and existing campaign checks. These
scenes can be loaded directly by tools; normal gameplay enters the campaign
scene through the menu.

## Eight-hero skill mapping

The mapping lives in `scripts/reaction_rules.gd` and follows hero identity even
when the four party positions are reordered. Slots below are zero-based logical
slots, retained for saved upgrade IDs.

| Hero | Response | Logical response slot / ID | Remaining ordinary skill |
|---|---|---|---|
| Warrior | Guard | 1 / 1 | Power Slash |
| Wizard | Disrupt | 1 / 3 | Fireball |
| Cleric | Recover | 0 / 4 | Holy Shield |
| Ranger | Sidestep | 0 / 6 | Multi Shot |
| Paladin | Guard | 1 / 9 | Holy Smite |
| Rogue | Sidestep | 1 / 11 | Swift Strike |
| Druid | Recover | 1 / 13 | Nature's Wrath |
| Gunner | Disrupt | 1 / 15 | Buckshot |

The response is always displayed on the right in battle and on the Heroes
upgrade page. Party positions use key pairs 1/2, 3/4, 5/6 and 7/8; even keys
activate responses. Touch hitboxes, key labels and Auto use the same mapping.
Arena taps leave targeting automatic.

Each hero has two response charges. Recharge times are Guard 11 s, Disrupt
11 s, Recover 12 s and Sidestep 10 s. Responses use charges instead of MP; the
remaining ordinary skill retains its original MP/cooldown logic. Disrupt damage
and Recover healing use the saved skill ID's existing power multiplier. Guard
and Sidestep retain fixed response timing and do not gain a power bonus from
rank; the training UI states this explicitly.

Prompts choose a living provider of the preferred role, preferring one able to
cast. For blockable/dodgeable attacks they can choose an available compatible
Guard/Sidestep alternative. A missing role gives an unavailable cue. Recover
targets a downed ally first, then the lowest health fraction. Auto responds only
after a visible windup and deliberately skips every fourth threat; it also uses
the selected heroes' ordinary skills and recovery responses.

## Campaign specials and damage

Source road lengths, encounter markers, wave composition, enemy/Boss HP,
basic-attack damage, skins and progression are retained. Response specials add
new timing and mitigation rules. The campaign does not inherit the trial's
fixed encounter roster, HP or damage.

### Ordinary enemies and Stage 1

Ordinary enemies use their existing combat kind to choose a telegraph:

| Kind | Response move |
|---|---|
| Orc, Skeleton, Golem | Slam |
| Goblin, Slime | Rend |
| Wolf, Bat | Pounce |
| Necromancer, Mushroom, Wraith | Howl |

Fenfang uses the fixed Slam → Howl → Pounce → Rend cycle. Its normal campaign
HP/damage and Stage 1 waves/road remain the source values. For these specials,
base damage is:

```text
enemy.damage × move.damage / 82 × 1.8
```

Move coefficients are Slam 82, Howl 69, Pounce 86 and Rend 95. Damage then uses
the existing 1.12 enrage multiplier, response mitigation and integer rounding.
For example, normal Fenfang's 30 damage yields an unmitigated Slam of 54 HP,
rather than the trial's fixed 82 HP. Howl and Pounce affect living allies;
Slam/Rend use the selected target. Rend can leave the existing wound/recovery
window. Ordinary enemies now have these specials in addition to their retained
basic attacks.

### Later Boss payloads

Stages 2–12 choose a response profile with `Rules.BOSS_MOVES`, while their visible
warning uses the stage's authored move name. On release, the controller delegates
to `battle.gd::_boss_special` with the captured response damage multiplier. The
existing payload retains its own targets, movement, damage coefficients,
projectiles, statuses, shields and phase conditions.

| Stage | Boss | Response profile | Retained payload |
|---|---|---|---|
| 2 | The Fallen Captain | Slam / Guard | Bone Cleave near the front line |
| 3 | Gorath, the Warlord | Slam / Guard | Wider Earthshatter cleave |
| 4 | The Azure Sovereign | Howl / Disrupt | Acid Rain projectiles |
| 5 | Morthis, Soul Binder | Howl / Disrupt | Soul Volley projectiles |
| 6 | The Bone King | Howl / Disrupt | Royal Judgement projectiles |
| 7 | Shardbreaker | Slam / Guard | Close shockwave and rear-target shards |
| 8 | The Spore Matriarch | Howl / Disrupt | Spore projectiles and root |
| 9 | The Drowned Oracle | Howl / Disrupt | Tidal Requiem projectiles |
| 10 | Nyx, the Echo Queen | Pounce / Sidestep | Farthest-target dive, area hit and stun |
| 11 | The Lantern Warden | Howl / Disrupt | Self ward and weakest-target tether shots |
| 12 | The Crystal Regent | Howl / Disrupt | Ward/barrage, then enraged collapse and nearby damage |

The later-boss cooldown remains 9.5 simulation seconds. Below 40% HP, campaign
boss attack rate retains the 0.82 multiplier. Reaction windup and recovery use
their existing enrage multipliers; Stage 1 follows the fixed-cycle reaction
cooldowns. Later bosses do not receive the Stage 1 damage formula on top of
their payload coefficients.

Disrupt cancels an interruptible Howl before payload release. A regular Guard
on a blockable Slam reduces damage by 75%; Perfect Guard stops it. Sidestep
avoids a dodgeable Pounce/Slam. Mitigation is applied when enemy projectiles
launch, so its damage reduction survives after the response window ends.
Successful protection restores root/stun values changed by that release;
Boss-owned wards and payload movement remain part of their authored behavior.

The projectile-hit hook restores the originating threat context at impact, so
unprotected direct and ranged Boss-special hits use the same failed recoil and
recent-loss recovery window. Damage-over-time wound ticks do not overwrite the
record of the triggering hit.

## Presentation and movement

Normal stages share the reaction warning/success HUD, two-charge controls,
actual-position knockdown/recovery, doubled retreat and continuous travel from
the landing point. Boss intro/enrage/defeat cues and Perfect holds now run in
campaign combat. Pause, x2, reduced motion and input buffering follow their
existing clocks and lifecycle rules.

The existing 3D response layers and Boss ground warnings are reused. Wolf
motion/fire and crimson awakening remain scoped to wolf identity, including
Fenfang and ordinary wolves; cave Boss skins retain their own art and animation.
No new texture, source image, catalog mapping, audio or render target is added.
See `wolf_presentation_v23.md` and `reaction_trial_v21.md` for the retained VFX.
The shared wolf attack layer tracks its owning wolf, so a different wolf's
interruption/death cannot clear the current charge or release.

## Verification

```sh
python3 tools/run_checks.py --godot /absolute/path/to/godot --output docs/qa/v24
python3 tools/build_assets.py --check
```

The runner defaults to all fifteen suites and isolates saves in temporary XDG
profiles. `campaign_reactions_v24_check` verifies all authored wave/Boss source
data, reordered identities for all eight heroes, touch/keyboard response mapping,
ordinary skill MP/cooldowns, upgraded damage/healing, missing providers, all later
Boss payloads, projectile protection, campaign menu entry and result persistence.
Existing suites retain the trial/presentation and legacy campaign regressions.

Full-stage campaign Auto smoke runs use permanently upgraded parties. They check
that the integration can complete all routes for those configurations; they do
not establish difficulty for unupgraded parties or a comprehensive manual
playthrough. Executed counts/logs and limitations are recorded in
`../VALIDATION.md` and `qa/v24/`.

Seven native 864 × 1536 Compatibility PNGs are in `../previews/v24/`. They cover
the reordered new-hero party at briefing, a Stage 2 mixed wave, Shardbreaker's
Guard warning and actual Perfect Guard, the Regent intro/enrage and the actual
victory/menu reward transition showing three stars. These deterministic renderer
fixtures preserve camera/actor positions; their metadata is in
`../previews/v24/capture_results.json` and log in `qa/v24/render_capture.log`.
They were rendered with desktop Mesa llvmpipe and inspected at native size;
they are not full-playthrough captures or hardware-performance evidence.

To reproduce the PNG fixtures, use a graphical display and an isolated user
profile:

```sh
capture_profile=$(mktemp -d)
XDG_DATA_HOME="$capture_profile/data" XDG_CONFIG_HOME="$capture_profile/config" XDG_CACHE_HOME="$capture_profile/cache" \
  /absolute/path/to/godot --path . --rendering-method gl_compatibility \
  --audio-driver Dummy --script res://tools/capture_campaign_reactions_v24.gd
```

v24 adds no gameplay video, mobile/Web export or ZIP.
Earlier v23 PNGs remain historical presentation evidence. `MANIFEST.json` still
describes the original v20 delivery rather than the v24 Git checkout.
