# BONEKEEP — v27.2.0 · Frostfall and the complete campaign

The corrected v27 builds on **v26**, with **30 stages, 20 heroes and 40 skill
slots**. It retains the Inferno and Sky Ruins expansions, campaign reaction
combat, Boss effects, and wolf fire/awakening presentation. Frostfall now
continues the campaign as stages **25–30**.

## Play

Open `project.godot` in **Godot 4.7.2**, Compatibility renderer, and press F5.
At camp, choose **TRY FROSTFALL** to play **chapter 28, Frostfall Keep** with
Dragoon, Rune Witch, Bard and Trapper at base stats. This isolated practice run
gives no rewards or campaign progress. The Stage 1 trial remains available.

Camp groups both trials under **Practice • No rewards**. In Campaign, the
underlined region tab shows which six chapters are on screen.
[View the v29 menus](previews/v29/menus.png).

The **Heroes** screen shows all 20 heroes. Filter by role or sort by level or
name, then select a hero to preview their next level. Tap a skill to see its
effect and gem cost before upgrading. [View the Heroes screen](previews/v29/heroes.png).

**Choose your party** shows your four equipped heroes above the same five-column
roster. Tap a slot, then a hero to assign them. Picking an equipped hero swaps
the two slots. The numbered badges update as you edit.
[View the party picker](previews/v29/party.png).

All 20 heroes now share the starter party’s larger heads and shorter limbs
across the roster, Camp and battle. Compare the original and revised cards
for [the Frostfall party](previews/v29/frostfall_heroes.png),
[Rogue through Frost Mage](previews/v29/crystal_inferno_heroes.png)
and [Paladin, Priest, Beast Tamer and the Sky Ruins party](previews/v29/roster_heroes.png).

| Region | Stages | Heroes added |
|---|---|---|
| Windridge | 1–6 | Warrior, Wizard, Cleric, Ranger |
| Crystal Caverns | 7–12 | Paladin, Rogue, Druid, Gunner |
| Inferno Bastion | 13–18 | Samurai, Frost Mage, Priest, Beast Tamer |
| Sky Ruins | 19–24 | Valkyrie, Monk, Alchemist, Sniper |
| Frostfall | 25–30 | Dragoon, Rune Witch, Bard, Trapper |

Frostfall unlocks after stage 24; later routes unlock sequentially. The supplied
screenshot's chapter number is a visual reference. Frostfall Keep occupies
chapter 28 so existing campaign stages retain their numbers.

Heroes automatically walk, attack and choose targets. Keyboard pairs **1/2,
3/4, 5/6 and 7/8** follow party slots. Existing heroes keep their charge-based
right responses and **PREPARE → NOW → SUCCESS** feedback. Winter heroes have
two MP/cooldown skills, including Sky Vault, Hex Burst, Valor Anthem and Frost
Snare in the right column. Auto/A, ×2/F, pause via Space/Esc and Reduce Motion
remain available.

During a reaction warning, match the symbol in the banner to the right-hand
skill on the indicated hero. Wait through **PREPARE**, then act on **NOW**.
**SUCCESS** appears when the response resolves. [Compare the combat HUD](previews/v29/combat.png).

The lower battle bar uses a common head scale across all 20 hero portraits.
[Compare the portrait framing](previews/v29/portraits.png).

Sky Vault traces the Dragoon’s leap to its landing. Healing Hymn marks the
recipients at their feet, and Suppress Fire shows a violet spark when the Sniper
interrupts a cast. [View the skills in battle](previews/v29/skills.png).

The separate [four-skill showcase](tools/skill_showcase/README.md) previews
cinematic 3D effects and spatial audio for Fireball, Sky Vault, Healing Hymn
and Suppress Fire. Regular battles retain their current presentation.
[View stills from the showcase](previews/v29/skill_showcase.png) or the
[standalone Warrior Power Slash preview](previews/v29/power_slash.png).

| Winter hero | Skills |
|---|---|
| Dragoon | Glacier Thrust · Sky Vault |
| Rune Witch | Frost Sigil · Hex Burst |
| Bard | Healing Hymn · Valor Anthem |
| Trapper | Piercing Bolt · Frost Snare |

## Saves and content

All v26 hero, skill and stage IDs retain their meaning. Existing saves keep their
wallet, party, upgrades, preferences and results; four hero ranks, eight skill
ranks and six stage results append as zero. Save schema 4 and the application
save directory remain unchanged. Saves written by the earlier 27.0.0/27.1.0
releases receive an explicit Frostfall ID migration. See
[the integration notes](docs/v27_v26_integration.md) for its scope and limits.

All 54 visual actors use eighteen isolated poses with actor-specific atlas sizes;
their original source sheets remain preserved. Winter actors retain foot-anchored
movement and the Sky Vault arc. Six detailed panoramas, a proportioned snow road,
foreground crystals and two depths of snowfall provide the winter scenery.
Reduce Motion disables decorative body transforms and freezes snow. Existing
artwork and source-image hashes are preserved.

## Development and review

```sh
python3 tools/build_assets.py --check
python3 tools/run_checks.py --godot /absolute/path/to/godot --output docs/qa/v27_corrected
```

Open the project once to import assets before CLI checks on a fresh checkout.
The runner uses isolated save profiles and includes the earlier campaign,
reaction, Boss/wolf, Inferno and Sky Ruins suites plus Frostfall and integration
coverage. See [VALIDATION.md](VALIDATION.md) for executed results and limits.

`tools/capture_v27_corrected.gd` creates desktop Compatibility PNGs under
`previews/v27_corrected`; it requires a graphical display and temporary XDG
data/config/cache directories. Earlier QA and previews remain historical evidence.
No gameplay recording is required by these tools.

`assets/catalog.json` owns the asset mappings. Rebuild generated animation,
UI and environment maps through `tools/build_assets.py`. Sources and provenance
remain under `art_source/`; exclude `.godot`/`.import` caches, saves and builds
from Git. `MANIFEST.json` still describes the original v20 package.

See [the display asset repair notes](docs/art/animation_repairs.md) for the
972-frame atlas contract, opaque floors, preserved gameplay geometry, and
reproduction commands.

See [Frostfall mechanics](docs/frostfall_v27.md),
[Sky Ruins mechanics](docs/sky_ruins_v26.md),
[the v26 integration correction](docs/v27_v26_integration.md), and
[CROSS_AI_HANDOFF.md](CROSS_AI_HANDOFF.md).
