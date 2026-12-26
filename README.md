# BONEKEEP — v30.0.0 · Sunken Reach

Sunken Reach adds **six stages, four heroes and six monster designs**, taking
the campaign to **36 stages, 24 heroes and 48 skill slots**. Sail from a wrecked
coast through living reefs and drowned ruins to the Abyssal Throne. The v30
branch includes the v29 roster menus, repaired animation atlases, portrait
framing, combat HUD, and existing skill effects and audio.

[Visual guide](previews/v30/sunken_reach.png) · [Campaign](previews/v30/campaign_sunken.png) · [Heroes](previews/v30/training_pearlkeeper.png) · [Final boss](previews/v30/abyss_sovereign.png)

## Play

Open `project.godot` in **Godot 4.7.2**, Compatibility renderer, and press F5.
At Camp, choose **TRY SUNKEN REACH** to play **chapter 31, Wrecklight Shore**
with Corsair, Tidecaller, Pearlkeeper and Harpooner at base stats. This isolated
practice run gives no rewards or campaign progress. Frostfall practice at
chapter 28 and the original Stage 1 trial remain available.

Sunken Reach is the sixth region. Clear chapter 30 to unlock Wrecklight
Shore, then clear each stage to open the next one. The **Heroes** screen shows all 24 heroes in one
roster, with role filters and sorting by level or name. Select a hero to preview
the next level, or select a skill to inspect its effect and upgrade cost.
**Choose your party** shows the four equipped heroes above the roster. Select a
slot, then a hero. Choosing an equipped hero swaps the two slots.

| Region | Stages | Heroes added |
|---|---|---|
| Windridge | 1–6 | Warrior, Wizard, Cleric, Ranger |
| Crystal Caverns | 7–12 | Paladin, Rogue, Druid, Gunner |
| Inferno Bastion | 13–18 | Samurai, Frost Mage, Priest, Beast Tamer |
| Sky Ruins | 19–24 | Valkyrie, Monk, Alchemist, Sniper |
| Frostfall | 25–30 | Dragoon, Rune Witch, Bard, Trapper |
| Sunken Reach | 31–36 | Corsair, Tidecaller, Pearlkeeper, Harpooner |

Heroes automatically walk, attack and choose targets. Keyboard pairs **1/2,
3/4, 5/6 and 7/8** follow party slots. Match the reaction warning symbol to the
right-hand skill on the indicated hero. Wait through **PREPARE**, act on
**NOW**, and watch for **SUCCESS**. Auto/A, ×2/F, pause via Space/Esc and Reduce
Motion remain available.

| Seafaring hero | Ordinary skill | Right response |
|---|---|---|
| Corsair | Broadside — sabre strike and nearby splash | Slipstream — timed party dodge |
| Tidecaller | Riptide — water burst and area root | Undertow — interrupt and short root |
| Pearlkeeper | Pearl Mend — heal living allies | Lifeline — heal or revive with a shield |
| Harpooner | Anchor Shot — heavy projectile and root | Reef Guard — timed party guard |

Ordinary seafaring skills use MP and cooldowns. Their right responses use two
recharging charges. Frostfall heroes retain both of their authored MP/cooldown
skills, including Sky Vault, Hex Burst, Valor Anthem and Frost Snare on the right.
Mixed parties retain each hero's own skill behavior.

## Music and sound

Camp, the road, Sunken Reach and boss fights each have a looping instrumental
theme. The music changes at the boss entrance and ends with a short victory or
defeat cue. A double ping marks **NOW** when a response is available. Listen
for the chime after a perfect response.

In [**Options**](previews/v30/audio_options.png), **Music**, **Sound effects**
and **Skill sounds** can be switched on or off separately. All three choices
are saved on this device. A save with Skill sounds muted starts with the new
channels muted too. **Reduce motion** only changes the visuals.

All 48 skills have spatial audio, including the eight Sunken Reach skills.
The original forty retain v29's 3D effects. The [v29 skill roster](previews/v29/skill_roster.jpg) and
[showcase tools](tools/skill_showcase/README.md) document that retained work.

## Saves and artwork

Existing hero, skill and stage IDs keep their meaning. Loading a v27.2/v29 save
preserves its wallet, party, upgrades, preferences—including Skill sounds—and
results. Four new hero ranks, eight skill ranks and six stage results start at zero.
Save schema **4** and the application save directory remain unchanged. Published
27.0.0/27.1.0 saves still receive the explicit Frostfall migration described in
[the integration notes](docs/v27_v26_integration.md).

The 54 existing actors retain v29's eighteen-pose repaired atlases. Ten new sea
actors add five source poses each, with explicit semantic mappings, portraits
and skill icons. Six new panoramas have matching road crops and drifting bubbles.
Reduce Motion freezes the bubbles. Original artwork and source hashes remain
preserved. See [Sunken Reach mechanics](docs/sunken_reach_v30.md),
[its art sources](art_source/sunken_reach/README.md), and the retained
[animation repair notes](docs/art/animation_repairs.md).

## Development and review

```sh
python3 tools/build_assets.py --check
python3 tools/run_checks.py --godot /absolute/path/to/godot --output docs/qa/v30
```

Open the project once to import assets before CLI checks on a fresh checkout.
The runner uses isolated temporary save profiles and retains the earlier
campaign, reaction, Boss/wolf, expansion, presentation and compatibility checks.
The new suites cover Sunken Reach skills, saves, menus, practice, full routes,
music transitions and the mixed stereo output.
See [VALIDATION.md](VALIDATION.md) for executed results and limitations.

`tools/capture_sunken_reach_v30.gd` creates desktop Compatibility stills under
`previews/v30`. It needs a graphical display and isolated XDG data/config/cache
directories. Historical previews, including the [v29 menus](previews/v29/menus.png),
[Heroes screen](previews/v29/heroes.png), [party picker](previews/v29/party.png),
and [combat HUD](previews/v29/combat.png), remain available.

`assets/catalog.json` owns asset mappings. Rebuild generated animation, UI and
environment maps through `tools/build_assets.py`. Keep `.uid` files and sources.
Exclude `.godot`/`.import` caches, saves, builds and recordings from Git.
`MANIFEST.json` still describes the original v20 package.
See [CROSS_AI_HANDOFF.md](CROSS_AI_HANDOFF.md) for the runtime contract.
