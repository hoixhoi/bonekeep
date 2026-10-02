# BONEKEEP — Crystal Caverns v7.0.0
Open project.godot in Godot 4.7.2, then press F5.

This release redesigns the four cave heroes, four cave monster families and six cave bosses. See CHANGELOG.md and VALIDATION.md. The still animation contact sheet is previews/v7_animation_review.png. Original sources are under assets/animations/source_v7; extracted sheets are assets/animations/v7_*.png. The gameplay frame map is scripts/animation_data.gd.

Existing save directory and progression are preserved. No gameplay video included.

# Small Heroes — Crystal Caverns v6.0.0

A playable portrait fantasy RPG with scrolling stages, animated characters,
melee/ranged combat, and end-of-stage bosses for **Godot 4.7.2**, styled around the supplied
reference. Eight recruitable heroes, sixteen skills, twelve campaign stages, permanent upgrades,
and a complete camp menu. Canvas: **864 × 1536**; desktop window: **432 × 768**.

## Version 6.0.0

The complete Crystal Caverns chapter contains **six stages (7–12)**, with
six distinct panoramas, authored enemy encounters, six bosses, and sequential
unlocks. It includes the original six Windridge stages and all eight heroes.
Choose any four heroes under **Heroes → Choose Your Party**. Cavern bosses reuse the
animated monster families at larger scale, with distinct combat patterns.

Compared with version 5, v6 adds Echoing Chasm, Lantern Ruins, and Crystal Heart,
expands the campaign menu to six cavern cards, repairs Druid Auto healing,
and fixes Paladin/Rogue skill targeting at the edge of boss range.

## Run

1. Extract the ZIP and import `project.godot` in Godot 4.7.2.
2. Press **F5** to open Camp.
3. Choose **Continue Adventure**, then **Enter Battle**.

No add-ons or external dependencies are required. Touch and mouse input work
throughout. The screen scales to fit the window with its portrait ratio intact.

## Menus

- **Camp:** party overview, campaign progress, star total, average party level,
  and a shortcut to the next uncleared stage.
- **Campaign:** twelve sequential stages across Windridge and Crystal Caverns pages. Select any card to see its enemy roster,
  encounter count, recommended level, best stars, and clear rewards. Locked stages
  show which stage must be cleared first. Cleared stages can be replayed.
- **Heroes:** select Warrior, Wizard, Cleric, Ranger, Paladin, Rogue, Druid, or Gunner. Compare current and next
  HP, MP, and attack before buying a level. Each hero also has two skills with
  individual permanent upgrades, rank indicators, costs, and power previews.
  Tap **Choose Your Party** and select a slot followed by one of the eight heroes.
  Four different heroes enter the next battle; already selected heroes swap slots.
  New heroes are available immediately, including in earlier stages.
- **Options:** automatic skill use, initial 1×/2× speed, floating damage/healing
  numbers, reduced idle motion, and a short play guide.

Hero upgrades use coins earned in battle. The initial level upgrade costs 180
coins; each further upgrade costs 90 more. Each upgrade adds 8% of base HP,
3 MP, 9% of base attack, and 5% of base skill power. Each hero can be upgraded
20 times, from level 18 to 38 (Cleric: 17 to 37).

Skill upgrades use gems. A skill starts at rank 0 and can reach rank 5. Each rank
adds 20% of base skill power; costs are 6, 10, 14, 18, and 22 gems. Power affects
skill damage, healing, and shield strength; MP, cooldowns, and stun durations
remain fixed. Hero and skill power bonuses add together. Insufficient funds and
maximum ranks cannot charge the wallet or buy an invalid upgrade.

## Campaign and rewards

| Stage | Recommended level | Encounters | First-clear coins | First-clear gems |
|---|---:|---:|---:|---:|
| The Old Road | 17 | 2 | 120 | 3 |
| Ruined Outpost | 18 | 2 | 170 | 4 |
| Windridge Pass | 20 | 3 | 230 | 5 |
| Moonlit Bridge | 22 | 3 | 300 | 6 |
| Blackthorn Keep | 24 | 3 | 390 | 8 |
| The Last Stand | 26 | 4 | 520 | 10 |
| Crystal Caverns | 27 | 3 | 630 | 12 |
| Fungal Depths | 28 | 3 | 750 | 14 |
| Sunken Sanctum | 30 | 4 | 900 | 16 |
| Echoing Chasm | 31 | 4 | 1050 | 18 |
| Lantern Ruins | 32 | 4 | 1200 | 20 |
| Crystal Heart | 34 | 5 | 1500 | 24 |

Stages use different enemy rosters, health/damage scaling, encounter counts,
route lengths, and background tints. The camera follows the party through a
redesigned Windridge landscape made from six separate scenery layers.
Stage 7 unlocks after the Bone King in Stage 6 falls. Switch to the
**CAVERNS 7–12** tab in Campaign to inspect all six cave stages. Six
cavern parallax environments use distinct cave panoramas, midground rocks,
camera-following floors, and closer crystal formations. The floor and foreground
scroll at 1.00× and 1.22×; distant panoramas and ledges scroll at 0.10× and
0.46×. Actors and HUD remain in their original depth order.

| Scenery layer | Speed relative to the road |
|---|---:|
| Sky, stars, moon, distant clouds | Fixed |
| Far mountains | 0.08× |
| Castle, bridge, waterfall | 0.14× |
| Woodland, fences, ruined walls | 0.46× |
| Battlefield ground | 1.00× |
| Near rocks and ferns | 1.22× |

The ground follows the same world coordinates as the fighters. Near foliage
passes in front at the bottom edge, while the controls and route bar stay fixed.
The castle is one continuous landmark; the other moving scenery strips repeat
with alternating mirrored tiles so their edges join without gaps. The woodland
and road overlap with a soft transition. Movement is driven by camera position,
so layers stop together when the camera stops and remain aligned after pausing.
Stage thumbnails and menu scenery use the same redesigned environment.

The **route bar** beneath the chapter title measures forward travel, with
encounter markers and a skull at the destination. Travel progress pauses during
fights. **100% means the boss arena has been reached, not that the stage is won.**
The label changes to Boss Battle, with a separate boss health bar. The stage
clears after the boss dies and its defeat animation completes.

| Stage | Boss | Special attack |
|---|---|---|
| The Old Road | Fenfang, the Alpha | Pounce and close-range strike |
| Ruined Outpost | The Fallen Captain | Sweeping melee cleave |
| Windridge Pass | Gorath, the Warlord | Ground slam around the boss |
| Moonlit Bridge | The Azure Sovereign | Acid projectiles at the party |
| Blackthorn Keep | Morthis, Soul Binder | Shadow projectile volley |
| The Last Stand | The Bone King | Royal Judgement against all living heroes |
| Crystal Caverns | Shardbreaker | Close shockwave + shards toward the rear |
| Fungal Depths | The Spore Matriarch | Spore Bloom volley and temporary root |
| Sunken Sanctum | The Drowned Oracle | Tidal Requiem spectral volley |
| Echoing Chasm | Nyx, the Echo Queen | Sonic Dive onto the farthest hero, with a short stun |
| Lantern Ruins | The Lantern Warden | Soul Tether targets the weakest ally while the boss gains a ward |
| Crystal Heart | The Crystal Regent | Prism Burst; below 40% HP, stronger Crystal Collapse barrage |

Bosses warn before their special attack and attack faster below 40% HP. Bosses
have shortened stun durations. Defeating a boss wins the stage; losing all four
heroes first ends the attempt.

- **One star:** clear the stage.
- **Two stars:** finish with all four heroes standing.
- **Three stars:** keep all four standing and finish with at least 70% of the
  party's combined maximum HP.

Defeating the stage boss is required for a clear. A first clear unlocks the next stage and grants the listed rewards. Replays
award one-third of the listed coins, rounded to the nearest coin, plus one gem
for each newly earned best star. Best stars never decrease. Defeated enemies
also award coins, independently of the clear bonus. There are no real-money
purchases. Every stage begins with a fully restored party.

## Battle controls

Heroes walk from left to right automatically; monsters approach from the right.
Units move into their own attack range before stopping to attack. Warrior,
Paladin, and Rogue fight up close; Wizard, Cleric, Ranger, Druid, and Gunner
fight from farther back. Arrows and
magic projectiles apply damage on impact. Tap an enemy to focus attacks when
that target is reachable; units otherwise engage the nearest opponent.
Tap a skill icon to cast it. Every skill consumes MP and has its own cooldown.
The blue number on each icon is its MP cost. MP regenerates during combat.

- **Auto:** toggle automatic skill use. Basic attacks always remain automatic.
- **×1 / ×2:** change the battle's simulation speed.
- **Pause:** top-right button. Resume or Return to Camp; earned coins are kept.
- **Advance:** the party resumes walking automatically after an encounter.
  Standing heroes recover 12% of maximum HP and 20 MP. Fallen heroes need the
  Cleric's Heal or Druid's Rejuvenate to revive; they do not recover automatically.
- **Back to Campaign:** use the center plaque after victory or defeat.

Keyboard: **1–8** cast skills, **A** toggles Auto, **F** toggles speed,
**Space / Escape** pauses, and **Enter** starts a standalone battle or returns after a result.
In menus, **Escape** closes stage details or returns to Camp; **Enter** starts
an unlocked stage while its detail panel is open.

| Hero | Skill | MP | Effect |
|---|---|---:|---|
| Warrior | Power Slash | 24 | Focused hit with nearby splash damage |
| Warrior | Shield Bash | 18 | Stuns an enemy and shields the Warrior |
| Wizard | Fireball | 32 | Target and nearby area damage |
| Wizard | Thunder | 42 | Damages and briefly stuns the horde |
| Cleric | Heal | 30 | Restores party HP and can revive allies |
| Cleric | Holy Shield | 36 | Shields every living hero |
| Ranger | Rain Arrow | 28 | Damages all living enemies |
| Ranger | Multi Shot | 20 | Hits up to three enemies |
| Paladin | Holy Smite | 28 | Holy melee hit, splash damage and a small party heal |
| Paladin | Divine Barrier | 36 | Shields every living ally |
| Rogue | Swift Strike | 22 | Two rapid melee hits |
| Rogue | Shadow Step | 30 | Blink strike and brief evasion |
| Druid | Nature's Wrath | 30 | Vine projectile that temporarily roots its target |
| Druid | Rejuvenate | 34 | Party revival and healing over time |
| Gunner | Buckshot | 24 | Three ranged pellets across reachable enemies |
| Gunner | Grenade | 38 | Slower explosive projectile with splash damage |

## Save data

Coins, gems, all eight hero levels, sixteen skill ranks, twelve best stars, chosen
party, and preferences are saved
locally in Godot's `user://small_heroes.cfg`. Saves occur on upgrades, preference
changes, encounter/stage results, returning to the menu, and normal application
close or mobile backgrounding. An interrupted journey is not resumed; saved
campaign progress and upgrades remain. Currency-only and original six-stage
saves migrate automatically, preserving coins, gems, all prior upgrades and stars.
Version 5 nine-stage saves retain their party and all nine results, adding three
empty result slots. Version 4 saves in the former Windridge application folder
are copied on first launch only if no Crystal Caverns save exists. The old save
file is left intact. The release version appears in Camp and project settings.
Invalid or duplicate party slots are repaired when loaded.

## Project files

- `scenes/game.tscn` and `scripts/menus.gd` — application entry point and menus.
- `scripts/progress.gd` — persistent campaign, upgrade, and reward rules.
- `scenes/main.tscn` and `scripts/battle.gd` — battle scene and combat logic.
- `scripts/fighter.gd` — character states, action timing, and frame selection.
- `scripts/road_stage.gd` — distance-based encounters and twelve boss definitions.
- `scripts/projectile.gd` — projectile movement and impact detection.
- `scripts/parallax_world.gd` — six scenery layers, camera ratios, repeated
  strips, woodland/road blending, foreground depth, and menu previews.
- `scripts/animation_data.gd` — generated atlas bounds and foot pivots, bundled
  as a Godot resource for export.
- `assets/` — environment, portraits/skills, and art provenance notes.
- `assets/animations/` — original 110 action frames plus four new heroes and four
  new enemies in two transparent five-pose sprite sheets. The battle atlas maps
  each character to ten animation timings; new walk/action poses repeat where
  the sheet supplies fewer than ten drawings.
- `assets/parallax/` — six independent background PNGs and their generation
  prompts; transparent layers preserve the generated alpha channel.
- `assets/crystal/` — six cave backdrops, floor, foreground, eight skill icons
  and art prompt notes. New assets were created with built-in image generation
  using the supplied screenshot as a visual reference.
- `tools/build_animation_map.py` — optional atlas-metadata rebuilding tool
  (Pillow, NumPy, SciPy). Not required to run or export the game.
- `previews/` — Godot menu and battle renders.
- `tools/campaign_check.gd` — menu, upgrade, unlock, reward, and save checks.
- `tools/gameplay_check.gd` — walking, attack range, hit timing, projectiles,
  animation, skills, revival, pause/speed, boss victory, defeat, and restart.
- `tools/capture_v6.gd` — reproducible still-image QA with a temporary save.
- `tools/crystal_check.gd` — migrated saves, party selection, new stages and boss
  clears, mixed parties, skill MP/cooldowns, root and evasion.

Run the checks from the project directory:

```sh
godot --headless --path . --script res://tools/campaign_check.gd
godot --headless --path . --script res://tools/gameplay_check.gd
godot --headless --path . --script res://tools/crystal_check.gd
```

Checks use temporary save files and leave the player's save untouched.

## Animation and validation

Original hero and monster types have ten action frames: idle, four walking phases,
attack wind-up, attack release, hurt, defeated, and a special/victory pose.
Attack/cast animations release their hit or projectile once at the correct time.
Heroes also use a recovery sequence when revived. New heroes and enemies have
five authored action drawings reused across ten logical animation frames.
Boss variants share their monster family's action frames; the Bone King has his own sheet. Idle movement
and defeat fades supplement the frame animations.

Verified in Godot 4.7.2 with **156 behavioral assertions** across three checks:
travel, enemy entry, range limits, delayed hits, projectile impact, cooldowns/MP,
revival, animation progression, pause, 2× speed, boss-only victory, twelve-stage
completion, menus, party selection, upgrades, rewards, mixed-party combat,
save reload, and legacy-save migration.

This remains a prototype with short animation loops. No video is included in
this release. Current still images are in `previews/v6_*.png`.
There is no audio, cloud sync, equipment inventory, or native app export.
Physical phone testing and Android/iOS exports have not been completed. Install
Godot export templates and the appropriate platform SDKs for those builds.
