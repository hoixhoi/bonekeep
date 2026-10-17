# v25 — Inferno Bastion implementation

Branch `v25` starts from v24 commit
`b8ee4835ba980d0d2585927f9e4217eac476d0c4`. The user confirmed implementation
of the stages and heroes from the supplied portrait gameplay screenshot.
The expansion is playable through the normal campaign controller.

## Content and progression

`inferno_content.gd` owns the appended stage definitions, wave compositions,
road lengths, bosses and new base hero stats. `Progress.STAGES` and the road
catalog append these definitions; stages 1–12 and their IDs remain unchanged.

| Stage | Name | Waves | Road | Boss HP | First-clear coins / gems |
|---|---|---:|---:|---:|---:|
| 13 | Ashen Approach | 3 | 3000 | 7100 | 1650 / 26 |
| 14 | Ember Gorge | 3 | 3250 | 7600 | 1800 / 28 |
| 15 | Cinderbridge | 3 | 3500 | 8200 | 1950 / 30 |
| 16 | Charred Sanctum | 4 | 3800 | 8900 | 2150 / 32 |
| 17 | Demon Gate | 4 | 4100 | 9700 | 2400 / 34 |
| 18 | Inferno Bastion | 5 | 4500 | 11200 | 2800 / 40 |

The existing campaign unlock and reward rules apply. A completed v24 save opens
stage 13; a fresh save still begins at stage 1. New heroes are available in the
roster immediately and can be mixed with earlier heroes. `preview_inferno_v25.gd`
provides an interactive review profile without overwriting player progress.

## Heroes and abilities

New IDs are Samurai 8, Frost Mage 9, Priest 10 and Beast Tamer 11. Their base
HP/MP/level values follow the screenshot cards. Existing IDs 0–7 and skill IDs
0–15 are unchanged; new skills use IDs 16–23. Each new hero's ordinary skill
is logical slot 0 and its response is slot 1, displayed on the right.

| Skill ID | Ability | Base behavior before permanent power bonuses |
|---|---|---|
| 16 | Blade Storm | 155 damage to nearby living enemies; 28 MP, 8s cooldown |
| 17 | Guard Stance | Existing Guard window, charges, mitigation and Perfect rules |
| 18 | Ice Lance | One 180-damage projectile; root 1.8s, or 0.65s for bosses; 38 MP, 9s |
| 19 | Blizzard | Existing Disrupt release, 45 base damage, plus nearby frost roots of 1.4s / 0.5s for bosses |
| 20 | Holy Light | Heal each living ally by up to 105; 40 MP, 12s |
| 21 | Sanctuary | Existing Recover/revive and recent-loss bonus, plus 55 shield capped at 160 before power bonuses |
| 22 | Whip Lash | 130 damage and root 1.5s / 0.5s for bosses; 26 MP, 7s |
| 23 | Summon Fang | Existing party dodge; successful dodge launches a 95-base-damage spirit wolf counter |

All ordinary damage/healing still occurs at the action release or projectile
impact. The successful-dodge event owns Fang's counter; its appearance alone
does not deal damage. Existing exposed-enemy multipliers can increase damage.
Holy Light heals living allies; Sanctuary owns revival. Guard/dodge timing
remains fixed. Damage, healing and Sanctuary shields use the saved skill power.

Auto uses the assigned response identities and the inherited visible-windup
rules, including deliberately missed threats. It casts Holy Light only when
party HP is below 82%. Manual casts retain normal MP/cooldown requirements.

## Encounters and presentation

Flame imps and fire drakes are ranged casters with interruptible specials;
lava slimes use Rend and hounds use Pounce. Bosses retain the shared 40% enrage
threshold and the campaign special clock. New payloads are:

- Pyreclaw: party fireball volley, interruptible by Blizzard/Disrupt.
- Vark: leap toward the farthest living hero, with a dodgeable area impact.
- Cindervex: stronger party fire breath volley, interruptible before release.
- Molten Heart: party eruption damage through block/dodge resolution.
- Kharon: close-range slam with ranged fireballs toward the rear line.
- Azhgor: larger slam and rear fireballs; enrage increases the rear barrage.

The reaction controller captures protection into projectile damage at launch.
Real damage records recovery windows and failed recoil. Existing landing/rise/
travel behavior, right-side responses, warning/success UI, pause, ×2 and reduced
motion remain active. Wolf-specific v23 fire remains tied to the original wolf
identity; neither the hound nor the summoned wolf takes ownership of that system.

New characters have sixteen-pose transparent sheets, dedicated portraits and
eight icons. Six distinct scenery crops share a new scrolling basalt/lava floor.
The spirit wolf is a separate temporary effect texture. See
[art provenance](art/inferno_v25.md). The two final bosses share the demon sheet,
with different tint, height, stats and payload.

## Menus, saves and checks

Campaign and hero training now have three region tabs. Training shows four
heroes per region; the party picker has an eight-hero legacy page and a four-hero
Inferno page. Long battle labels use fitted sizes or two lines.

Save schema remains 4 and the application name is unchanged, preserving its
existing user-data directory. Loading grows the hero/skill/star arrays to
12/24/18 with zero defaults, retaining wallet, ranks, party, options and old
stars. Party and upgrade bounds use the current roster size. Tests use isolated
save profiles; no test writes over player progress.

`inferno_v25_check.gd` covers old-save migration, party persistence, UI routes,
new ability costs/releases, actual Guard/Disrupt/revive/dodge results, paused
input and all six complete journeys through the menu's reward handling.
Existing regressions now accept the expanded asset counts and use full-length
save fixtures. The original eight response mappings remain explicitly asserted;
new roles are checked separately. v24 source/payload and full-campaign tests
also cover the appended stages with an existing-hero party.

Executed results and limitations are in [VALIDATION.md](../VALIDATION.md).
Controlled Compatibility stills are under `previews/v25`. No gameplay video,
audio, exported build, ZIP or mobile/Web measurement is included. `MANIFEST.json`
continues to describe the original v20 archive.
