# Art direction and asset provenance

The user-supplied portrait RPG screenshot was used as the style and composition
reference. The three original base bitmap assets were created with the **built-in image
generation tool**, then copied into this project. The original generated files
are preserved; Godot selects atlas regions at runtime. No background characters,
health bars, damage numbers, or skill labels are baked into the environment.

The runtime UI is drawn in Godot. Its labels, HP/MP bars, cooldown masks, currency
counters, pause state, targeting, and control states reflect the actual game.
The `preview.png` file and every image in `previews/` are actual Godot renders.
Camp, campaign, training, and options reuse the existing atlases. All menu
text, frames, navigation symbols, locks, costs, stats, and rank indicators are
drawn by Godot and connected to the progression system.

## Background prompt

Use case: stylized-concept. Asset type: clean background environment plate for
an actual Godot pixel RPG. Use the supplied screenshot as a style and composition
reference. Generate only the background of the upper battlefield; remove every
character, monster, spell, health bar, number, UI panel, menu, label, and text.
Do not include the bottom UI. Match detailed crisp 16-bit medieval fantasy pixel
art: twilight cobalt and violet sky, moonlit castle on the upper right cliff,
tall waterfall, distant mountain silhouettes, stone bridge, ruined stone wall
and crimson lion banner on the left, skull-banner post and hanging lantern on
the right, warm torch on the left. The lower two-thirds is an empty cobbled/dirt
combat lane with weeds and stones. Ground extends to the bottom. Keep scenery
near the edges and top. No blur, no UI, no characters, no visible letters.

Requested canvas: 1024 × 1152. Delivered asset: 1182 × 1330, RGB.

## Character atlas prompt

Use case: stylized-concept. Asset type: production sprite atlas. Use the screenshot
as a strict character style reference. Ten full-body characters on a genuinely
transparent background, five columns by two rows, generous padding, no overlap
or cropped weapons, no grid or names. Top row: brown-haired Warrior in silver
armor with red scarf/cape and sword, blue-robed pointed-hat Wizard with orb staff,
white-and-red hooded female Cleric with gold staff, green hooded Ranger with bow,
and large green Orc with spiked armor and club. Heroes face right; Orc faces left.
Bottom row: green Goblin with sword and shield, Skeleton with sword and shield,
charcoal Wolf, purple hooded skeleton Necromancer with flaming staff, blue Slime.
All enemies face left. Battle-ready poses, detailed crisp 16-bit pixel art, dark
outlines, chibi proportions, rich shading, costumes close to the reference.
No scenery, text, HP bars, UI, floor, or shadows outside the sprites.

Requested canvas: 2000 × 800. Delivered asset: 1983 × 793, RGBA. The generated
layout is not an exact grid; `REGIONS` in `battle.gd` stores the inspected bounds
of each character so weapons and limbs remain intact.

## Skill icon prompt

Use case: stylized-concept. Asset type: runtime atlas of eight square pixel fantasy
RPG ability icons, exact four-column by two-row grid. The screenshot's ability
buttons are the style reference. Thin ornate metallic frames, navy interiors,
vivid magic glow, detailed crisp pixel art, no text or numbers. Row one: luminous
silver sword slash on red, silver shield with orange impact burst, orange-yellow
fireball, blue-white lightning. Row two: green healing plus, radiant golden holy
shield, three green glowing arrows, two white arrows on emerald. No characters,
scenery, labels, or extra slots.

Requested canvas: 1024 × 512. Delivered asset: 1774 × 887, RGBA. Each runtime cell
is 443.5 × 443.5 pixels; the icons are drawn over the opaque UI panel.

## Scrolling-combat revision

New action sheets are documented in `animations/ART_NOTES.md`. They provide
110 poses for ten regular character types plus the Bone King. The original
character atlas remains in use for menu portraits, stage rosters, and cards.
