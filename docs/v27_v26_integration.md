# v27.2 integration of v26 and Frostfall

The corrected `v27` contains the full v26 campaign followed by Frostfall. It
merges v26 commit `19a412edec863e25c12876b186e0760a6cd98ee6` into the existing
v27 history ending at `8fb13c4`; it does not replace either published history.

The original 27.0.0/27.1.0 work branched from the v20 import `fe4d35a` instead of
v26. Its winter IDs therefore overlapped Inferno, and it omitted Sky Ruins and
the intervening reaction/presentation updates. This correction uses v26 as the
shared runtime baseline and appends the winter content after it.

## Content retained

| Content | Preserved behavior |
|---|---|
| v21 | Boss warnings, Perfect Guard and enrage effects |
| v23 | Wolf attack motion, fire effects and crimson 3D awakening |
| v24 | Campaign-wide reaction controller, response layout, warnings and success feedback |
| v25 | Inferno Bastion stages 13–18, Samurai, Frost Mage, Priest and Beast Tamer |
| v26 | Sky Ruins stages 19–24, Valkyrie, Monk, Alchemist and Sniper |
| v27 | Six Frostfall routes, four winter heroes, eight skills and refined winter art/motion |

Earlier combat values, Boss cycles and enrage rules remain authoritative.
Automatic targeting, doubled retreat, landing-based recovery/travel, pause,
×2 and Reduce Motion retain their existing behavior. The shared campaign
controller runs all thirty stages; existing response roles remain attached to
hero identity and party order.

## Stable IDs

IDs below are zero-based; displayed campaign chapter numbers are one greater.

| Data | v26 retained range | Corrected Frostfall range | Published 27.0/27.1 winter range |
|---|---|---|---|
| Heroes / hero ranks | 0–15 | 16–19 | 8–11 |
| Skills / skill ranks | 0–31 | 32–39 | 16–23 |
| Stages / star results | 0–23 | 24–29 | 12–17 |
| Ordinary enemy types | 0–20 | 21–25 | 12–16 |

The combined game has **20 heroes, 40 skill slots and 30 stages**. The catalog
has **54 visual actors, 798 authored poses, 20 portraits, 40 skill icons and
43 environment textures**. Source image paths, pixels, hashes and reviewed
frame/foot metadata remain preserved.

Frostfall chapters are now:

| Chapter | Route | Boss |
|---|---|---|
| 25 | Snowbound Approach | Snowfang, the White Hunter |
| 26 | Frozen Causeway | Rimewing, the Ice Drake |
| 27 | Whispering Pines | The Pale Cantor |
| 28 | Frostfall Keep | The Frost King |
| 29 | Crown of Winter | Hailstone, the Summit Warden |
| 30 | Heart of the Blizzard | Borealis, the Eternal |

The screenshot’s chapter 16 label remains part of the source reference;
Frostfall Keep uses chapter 28 so Inferno and Sky Ruins retain their progression.
Camp's TRY FROSTFALL opens chapter 28 with the four winter heroes at base stats.
Practice gives no rewards and leaves the player's save, wallet, party, ranks,
preferences and campaign results intact.

## Skills and menus

Campaign and training navigation have five region pages. Party selection spans
three pages, exposing all twenty heroes. Mixed parties can play earlier unlocked
routes or the new winter region.

Heroes 0–15 retain their right-side response roles, charge timings and existing
skill IDs. Winter heroes retain both of their original MP/cooldown skills; Sky
Vault, Hex Burst, Valor Anthem and Frost Snare remain their right-column skills.
The controller keeps each hero's resource and release rules in mixed parties.
The complete winter behavior table is in [Frostfall mechanics](frostfall_v27.md).

Winter scenery routing begins at index 24. Inferno and Sky Ruins continue to
select their own environment sets. Six detailed winter panoramas, the snow road,
foreground depth, deterministic snowfall, sixteen-pose sheets and foot-anchored
motion retain the refined v27 presentation. Catalog `preview_bounds` preserves
readable hero sizes in camp, training and the party picker.

## Save migration

Save schema remains **4**, and the application data directory remains
`Small Heroes - Crystal Caverns`.

Loading a v26 save preserves its existing sixteen hero ranks, thirty-two skill
ranks, twenty-four stage results, selected party, wallet and preferences. The
four winter ranks, eight winter skill ranks and six winter star results append
as zero. Earlier compatible releases continue through the existing validation
and padding path.

Schema-4 saves carrying exact release `27.0.0` or `27.1.0` receive a separate
migration because those releases stored Frostfall in overlapping slots. Winter
hero IDs/ranks 8–11 move to 16–19, winter skill ranks 16–23 move to 32–39, and
winter results 12–17 move to 24–29. Selected winter party IDs move with them.
The first eight hero ranks, first sixteen skill ranks, first twelve stage
results, wallet and preferences retain their saved values. Newly restored
Inferno/Sky slots begin with their default values when no valid saved entry
exists.

This migration preserves the values present in the save. It cannot reconstruct
v26 entries already overwritten or truncated when an earlier v27 release saved
the smaller arrays.

## Reproduction and evidence

```sh
python3 tools/build_assets.py --check
python3 tools/run_checks.py --godot /absolute/path/to/godot --output docs/qa/v27_corrected
```

The runner retains the earlier campaign, reaction, Boss/wolf, Inferno and Sky
Ruins checks alongside Frostfall and explicit integration/save migration checks.
Use `tools/capture_v27_corrected.gd` with a graphical display and temporary XDG
data/config/cache directories for PNG review under `previews/v27_corrected`.
The capture covers combined-region menus, retained Inferno/Sky combat and winter
combat/practice. See [VALIDATION.md](../VALIDATION.md) for actual executed checks
and platform limits.

Earlier QA and previews, including `docs/qa/v27`, `docs/qa/v27_refined` and their
PNG directories, remain historical records of the pre-correction versions.
`MANIFEST.json` remains the original v20 package inventory. Desktop checks do
not establish mobile/Web exports or hardware performance.
