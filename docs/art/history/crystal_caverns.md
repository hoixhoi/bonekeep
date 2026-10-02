# Crystal Caverns asset notes

These raster images were generated with the built-in image-generation
tool, using the player's Crystal Caverns screenshot as a style and subject
reference. All new images are bundled in the Godot source ZIP. No generated
asset is fetched at runtime.

| File | Production prompt / subject |
|---|---|
| `../animations/crystal_heroes.png` | Transparent 4-row × 5-column crisp pixel art atlas; rows Paladin (blue and gold armor, holy hammer), Rogue (violet hood, dual daggers), Druid (forest green antlers and staff), Gunner (leather goggles and gun); columns idle, walk, attack, hurt, victory; all face right. |
| `../animations/crystal_monsters.png` | Transparent 4-row × 5-column crisp pixel art atlas; rows cyan-spiked dark crystal golem, purple bat, violet mushroom spider, translucent cyan wraith; columns idle, walk, attack, hurt, defeated; all face left. |
| `cavern.png` | Wide cobalt and violet side-view Crystal Caverns panorama with distant arches, cyan waterfalls, hanging rocks and luminous crystals, for a slowly scrolling background. |
| `fungal.png` | Wide violet Fungal Depths panorama with huge luminous mushrooms, spores, subterranean lake, ruins and cyan crystals, for a slowly scrolling background. |
| `sanctum.png` | Wide turquoise Sunken Sanctum panorama with broken temple arches, distant spectral portal, underwater reflections, waterfalls and scattered crystals. |
| `floor.png` | Repeatable dark blue stone cave floor with small cyan crystals and shallow teal puddles, for scrolling at the actors' travel speed. |
| `near.png` | Transparent parallax foreground with dark rocks and cyan and violet crystals in its lower portion, keeping its upper portion fully transparent. |
| `skills.png` | Four-column × two-row framed pixel art skill icon atlas: Holy Smite, Divine Barrier, Swift Strike, Shadow Step, Nature's Wrath, Rejuvenate, Buckshot, Grenade; no text. |

The art was generated with instructions for pixel art, generous sprite-cell
padding, no labels or watermark, and preservation of genuine alpha for actor
atlases and the foreground. `tools/build_animation_map.py` reads opaque bounds
from each source image and generates the packed atlas metadata; it never
changes the image pixels. The game samples sprites using nearest filtering.

## Version 6 additions

`chasm.png`, `ruins.png`, and `heart.png` are new distant panoramas generated
with the built-in image-generation tool from the supplied screenshot.
See `GENERATION_PROMPTS_v6.md` for the complete prompts. They are included
as unmodified generated PNGs. Each route uses an independent background,
midground rocks, floor, and foreground moving at 0.10×, 0.46×, 1.00×, 1.22×.
The new cavern bosses use the existing monster action sprites, scaled and
tinted, with their own names and combat mechanics.
