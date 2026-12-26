# Crystal and Frostfall pose additions

These nine retained raw RGBA generation outputs provide 48 accepted new poses: one special
impact and one guard for each of 24 existing actors. Image generation used each
actor's original sheet as an identity, costume, facing and pixel-style reference.
Original production sheets remain untouched.

`manifest.json` records the original reference path, generated-image SHA-256,
explicit integer crop windows, local foot pivots and one uniform native-pixel
scale per actor. Every generated pose was reviewed beside its original idle at
that common scale with a foot guide. Attached effects may extend past the body;
the foot pivot follows body support rather than the effect's bounding box.

The two columns are special impact and guard. Sheet rows are:

| Sheet | Actors from top to bottom |
|---|---|
| `paladin.png` | Paladin |
| `crystal_heroes.png` | Rogue, Druid, Gunner |
| `crystal_enemies.png` | Golem, Bat, Mushroom, Wraith |
| `crystal_bosses_a.png` | Shardbreaker, Spore Matriarch, Drowned Oracle |
| `crystal_bosses_b.png` | Echo Queen, Lantern Warden, Crystal Regent |
| `winter_heroes.png` | Dragoon, Rune Witch, Bard, Trapper |
| `winter_enemies_a.png` | Snow Yeti, Ice Wraith, Frost Drake |
| `winter_enemies_b.png` | Snow Wolf, Ice Slime; superseded Frost King pair retained for provenance |
| `frost_king.png` | Frost King, regenerated with a wider transparent gutter |

The accepted 48 crops pass a component-boundary audit: all 248 substantial
alpha components are wholly contained by one crop. Detached effects and
equipment are retained. All 24 packed contact sheets were reviewed at a common
scale per actor with foot guides, including the separated Frost King pair.

Prompts requested complete silhouettes, distinct special-impact and defensive
guard body poses, retained weapons and equipment, compact effects and generous
transparent separation. Heroes face right and creatures/bosses face left.
The raw RGB channels can contain color beneath transparent pixels: use RGBA
compositing when reviewing or importing them. No background removal or pose
invention was performed with image transforms. Cropping, scaling and atlas
packing are delegated to the project asset pipeline.
