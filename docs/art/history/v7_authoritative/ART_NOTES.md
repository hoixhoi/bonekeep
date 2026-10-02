# Version 7 character art

All fourteen PNGs were generated and refined using the built-in image-generation
tool, with genuine transparency. Their final generated pixels are copied into
this project unchanged. Python only measures alpha components and writes atlas
metadata; it does not repaint, resize or cut up the images. Godot renders regions
from the original PNGs with nearest filtering.

The supplied Crystal Caverns reference and historical v6 atlases informed the
hero/monster identities and pixel style. The six cavern bosses are original
designs. Their sprites have independent sheets and no runtime recolor or crown
overlay. Windridge's existing characters remain on their original atlases.

## Production design specification

Create a production animation atlas for a side-view pixel RPG: one consistent
character per sheet, crisp detailed 16-bit pixel art, dark outlines, stable body
proportions and equipment. Sixteen full-body drawings, four columns by four rows,
true transparent background. Heroes face right; monsters and bosses face left.
No labels, scenery, grid, cast shadows or UI. Keep all weapons, limbs and wings
inside isolated sprite bounds. Four distinct locomotion phases, separate attack
anticipation/release/recovery, and an unmistakably horizontal defeated body.

| File | Subject and action direction |
|---|---|
| `paladin.png` | Ivory-silver and gold armored knight, blue plume/cape, one round buckler and one rectangular runic warhammer; rightward hammer swing and divine guard. |
| `rogue.png` | Violet hood, charcoal leather, teal sash, two curved silver daggers; rightward dual strike and crouched shadow step. |
| `druid.png` | Forest-green cloak, ivory antlers, brown hair, oak staff with emerald orb; staff thrust and open-palm nature spell. |
| `gunner.png` | Copper leather coat, blue goggles, red scarf, brass blunderbuss; aimed shot/recoil and separate belt-grenade throw. |
| `golem.png` | Slate boulder body, cyan crystal ridges, heavy fists and two rocky legs; alternating heavy strides and leftward punch. |
| `bat.png` | Indigo furry bat, violet membrane wings, red eyes and tiny talons; four wing phases, bite and scream. |
| `mushroom.png` | Violet cyan-spotted mushroom cap, ivory face, six jointed dark legs; crawl, rear back, leftward spore attack, flattened defeated cap. |
| `wraith.png` | Pale cyan hood-shaped spectral body, dark face, luminous eyes, two long hands and flowing tail; hover, claw swipe, channel and horizontal remnant. |
| `shardbreaker.png` | Obsidian minotaur titan, sweeping cyan horns, glowing chest core, massive crystal fists and gold wrist shackles; punch, charged ground slam, collapsed stone body. |
| `spore_matriarch.png` | Tiered wine-magenta fungal canopy, mint spots, gold fungal crown shoots, ivory mask face and six jade-black legs; crawl, claw sweep, cap flare and spore exhalation. |
| `drowned_oracle.png` | Pale-blue temple spirit, coral headdress with antique-gold halo, flowing teal robes/tail and aqua-pearl staff; hover, staff thrust and commanding tide gesture. |
| `echo_queen.png` | Royal charcoal bat-dragon, silver tiara, gold eyes, plum wings with turquoise crescents, tiny hind claws and pointed tail; wing phases, bite lunge and sonar scream. |
| `lantern_warden.png` | Bronze-black armored sentinel, cyan soul flame inside cage helmet, teal cape, attached chain lantern and crescent axe; march, axe sweep and extended lantern spell. |
| `crystal_regent.png` | Faceted white-amethyst monarch, navy mask, violet-gold crown, cobalt crystal cloak and magenta-core greatsword; measured stride, leftward slash, chest-prism charge and release. |

## Pose order

| Index | Pose | Runtime use |
|---:|---|---|
| 0–1 | Idle / breathe | Slow idle loop; Reduced Motion holds 0 |
| 2–5 | Four walk, crawl or flight phases | 8.5 frames/second loop |
| 6 | Attack anticipation | Hold before combat release |
| 7 | Attack strike | Show with normal attack / weapon skill release |
| 8 | Attack recovery | After impact, before idle |
| 9 | Cast preparation | Hold before spell/throw release |
| 10 | Cast release | Show with spell/throw or boss special release |
| 11 | Hurt | Damage reaction / stun |
| 12 | Falling / kneeling | First 0.2s of defeat; middle of revival |
| 13 | Defeated horizontal | Hold while dead/down; start of revival |
| 14 | Victory / taunt | Surviving hero victory; available in preview |
| 15 | Special charge | Boss telegraph |

Sixteen poses are authored in every sheet, although not every creature uses every
available action in normal combat. The four walk frames never repeat one drawing.
The final defeated pose is separate from victory. The release flag used for game
damage/projectiles also controls the strike pose, preventing early visual hits.

## Prompt records and refinements

`prompts.json` records the initial four hero prompts. `crystal_regent_prompt.txt`
records the final boss's creation prompt. The production specification and subject
table above document the remaining generation briefs. The exact final refinement
prompts are included as `hero_spacing_prompt.txt`, `monster_spacing_prompt.txt`,
`boss_spacing_prompt.txt`, and `paladin_weapon_prompt.txt`.

Spacing revisions reduce complete figures inside their cells and add blank gutters.
Paladin's final targeted revision restores the rectangular hammer in idle, breath
and the second passing pose. Druid received a spacing pass to separate her raised
staff from the figure above it. Source pixels remain untouched after selection.

`anchors.json` contains reviewed body-root coordinates rather than rectangle
centers, plus head/torso crops for hero portraits. Rectangles follow actual alpha
bounds rather than assuming generated cells are perfectly uniform. The builder
requires sixteen principal figures and rejects any region containing another
figure's pixels. Flying Bat's walk anchors follow the eyes so changing wing
height does not move its body up and down. The scale for all poses of a character
uses that character's idle height; individual poses are never stretched to fit.

`previews/animation_*.png` (at project root) shows all 224 extracted poses rendered
by Godot with a ground guide and body root. Open `scenes/animation_lab.tscn` for
live playback. No video was created.
