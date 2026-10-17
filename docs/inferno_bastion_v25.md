# v25 — Inferno Bastion expansion brief

Status: branch preparation; gameplay and new artwork are not implemented.
Branch: `v25`, based on `v24` commit
`b8ee4835ba980d0d2585927f9e4217eac476d0c4`.

The user requested a v25 branch for a new set of stages and heroes using the
attached portrait gameplay screenshot as the reference. This brief records
what is visible and proposes an implementation scope. The screenshot remains
in the task conversation; it has not been imported as a game asset.

## Reference content

The screenshot labels the setting **Inferno Bastion**, with the objective
“Break through the demon guard!” Its battlefield uses a burning gothic fortress,
lava falls and channels, dark broken rock platforms, chains, banners and braziers.
The dominant environment colors are charcoal, red, orange and molten yellow.
Hero effects use distinct red, icy blue, gold and green/blue accents.

| Hero | Appearance | Left skill in reference | Right skill in reference |
|---|---|---|---|
| Samurai | Black hair, red scarf, dark armor, katana | Blade Storm | Guard Stance |
| Frost Mage | Pale hair, blue hood and robe, ice staff | Ice Lance | Blizzard |
| Priest | White and gold hooded robes, radiant staff | Holy Light | Sanctuary |
| Beast Tamer | Green hood, leather equipment, whip, spectral blue wolf | Whip Lash | Summon Fang |

The opposing force includes a winged fire dragon, small flame imps, a molten
slime, a horned lava hound and a large armored, horned demon as the boss.
These are visual descriptions; the screenshot supplies no individual enemy names.

The presentation retains the portrait battlefield, party/enemy HP bars, four
hero cards, two skill buttons per hero, Auto, pause and ×2 controls. The displayed
chapter number, levels, wallet and HP/MP values are reference UI values, not
approved campaign numbering or combat balance.

## Proposed stage set

Append an Inferno region after the existing twelve stages. Six routes fit the
current six-stage regional structure; the following names and order are proposals,
not additional names found in the screenshot.

| Proposed stage | Working name | Environment / encounter focus |
|---|---|---|
| 13 | Ashen Approach | Burned outskirts; flame imps and molten slimes |
| 14 | Ember Gorge | Lava channels and rock platforms; hound charges |
| 15 | Cinderbridge | Broken bridges and hanging chains; dragon pressure |
| 16 | Charred Sanctum | Ruined halls and braziers; mixed demon guards |
| 17 | Demon Gate | Fortress ramparts; elite mixed waves |
| 18 | Inferno Bastion | Lava-fall throne approach; armored infernal boss |

Give each route its own authored waves, road length, boss encounter and rewards.
Keep existing stage IDs 0–11 and their saved stars intact. The screenshot's
“Ch. 8” does not replace the existing Fungal Depths stage.

## Implementation work

- Add the four heroes as IDs 8–11, with distinct transparent animation sheets,
  portraits and eight skill icons registered through `assets/catalog.json`.
  Retain the existing hero IDs 0–7 and skill IDs 0–15; append new skill IDs.
- Author the Inferno environment layers, enemy sprites and boss artwork with
  the established nearest sampling, semantic poses and foot anchors. Preserve
  source images and provenance under `art_source/` and `docs/art/`.
- Extend stage data, roads, enemy rosters, wave compositions and boss payloads,
  then expose the new region through Campaign and the four heroes through
  selection and training.
- Integrate with the v24 `campaign_battle.tscn` reaction controller. Samurai,
  Frost Mage, Priest and Beast Tamer should cover Guard, Disrupt, Recover and
  Sidestep respectively. The screenshot's right-side abilities must be designed
  around those response roles; especially Blizzard, Sanctuary and Summon Fang
  need explicit response behavior rather than silently becoming extra ordinary
  attacks. Their exact effects and balance remain implementation work.
- Preserve automatic targeting, right-side responses, PREPARE/NOW/SUCCESS
  feedback, actual-position retreat/rise/travel, pause, ×2 and Reduce Motion.
  Keep existing boss cycles, enrage rules and earlier campaign content.
- Generalize fixed eight-hero/sixteen-skill limits and menu pagination. Extend
  saved arrays with zero defaults while preserving wallet, upgrades, party,
  options and existing stars. Test both older saves and new-hero parties.
- Set release metadata and update the README, handoff, changelog and validation
  report when the playable v25 implementation is ready. This preparatory branch
  keeps v24 runtime version metadata.

## Completion checks for the playable expansion

1. A fresh or existing v24 save can enter the campaign, select old/new mixed
   parties, upgrade all new skills and save/reload without losing progress.
2. The new region unlocks after the existing final stage; all new stages can be
   completed through normal travel, waves, boss defeat and reward handling.
3. New heroes have functional attacks, left skills and right responses. Prompts,
   input mappings and Auto use the actual party identities.
4. Each new enemy/boss has readable windup, release, impact, hurt and defeat
   states; damage and success feedback occur from actual combat events.
5. Catalog consistency and the existing Godot regression suites pass. Add focused
   coverage for the expanded roster, save loading, stage routing and new combat.
6. Capture representative Compatibility screenshots for the new region, hero
   cards, response effects, boss presentation and results. Record only checks
   actually run; mobile/Web testing and video capture are separate work.
