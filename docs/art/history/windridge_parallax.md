# Windridge parallax art

Generated with the built-in image-generation tool, using the original Windridge background as a style reference. These are six independent PNG layers; transparency is preserved exactly as generated. All image scaling, clipping, repetition, and blending take place in Godot.

| Asset | Camera ratio | Use |
|---|---:|---|
| sky.png | 0.00 | Fixed sky, moon, stars, distant clouds |
| mountains.png | 0.08 | Far atmospheric mountains |
| castle.png | 0.14 | One castle, bridge, and waterfall landmark |
| woodland.png | 0.46 | Pines, ruined walls, fences, and torches |
| road.png | 1.00 | Fighting surface aligned with world positions |
| foreground.png | 1.22 | Low rocks and ferns drawn after the actors |

Repeated scenery uses alternating mirrored tiles. Adjacent tiles share the same source edge, preventing a color jump or open seam when the camera crosses a repeat boundary. The castle is a single landmark, not a repeated tile. Ground opacity ramps up over its first 50 screen pixels to blend into the woodland floor. The HUD is drawn after foreground foliage and stays fixed.

## Final generation prompts

### sky.png

Transparent background: false.

Use case: stylized-concept. Asset type: opaque SKY ONLY background layer for a horizontally scrolling 2D pixel-art fantasy RPG. Image 1 is a style reference only (the old full game background). Redesign as a separate production parallax layer. Wide landscape 1536x1024. Rich crisp SNES-era pixel clusters, deep royal midnight blue at the top, muted lavender twilight horizon near the bottom; sparse tiny stars; a small pale full moon high on the right, thin gentle banks of distant purple clouds near the bottom third, broad open negative space. Fill all pixels with sky. NO land, mountains, castle, buildings, trees, ground, characters, text, UI, borders, or frame. Keep the same moonlit Windridge palette as the reference, with quieter details so it sits behind gameplay. The sky itself will be stationary and other cutout layers will move over it.

### mountains.png

Transparent background: true.

Use case: stylized-concept. Asset type: FAR MOUNTAINS ONLY transparent parallax layer for 2D pixel-art fantasy RPG. Image 1 is a style reference only. Wide panoramic 1536x512 asset. A continuous horizontally repeating blue and lavender mountain ridge, clear crisp pixel clusters matching the old Windridge game background, deep atmospheric distance and restrained low contrast. Several irregular jagged mountain peaks of varying height across the entire width, tallest peaks around upper third, broad fully opaque blue mountain mass extending to the bottom edge. The silhouette spans left edge to right edge with matching heights and colors at both ends for horizontal repetition. All sky above the mountain silhouette must be genuinely transparent alpha. No sky pixels, clouds, moon, stars, castle, bridge, trees, forest, land path, characters, text, UI, outline frame, or white background. Side-on scenic landscape layer, not an isolated centered object.

### castle.png

Transparent background: true.

Use case: stylized-concept. Asset type: isolated castle landmark with real transparent background for a layered 2D pixel-art RPG. Image 1 is style reference only. Landscape 1536x1024. Redesign the moonlit Windridge castle as ONE elegant distant gothic castle with several slender pointed towers, tiny warm gold windows, sitting on a blue crag and a narrow luminous blue waterfall down the cliff. On its left, a short old stone aqueduct bridge approaches the castle and extends toward the left. Arrange the castle in the right half and cliff below it. Keep all of the castle, bridge and cliff fully inside the image with transparent space around the silhouette; cliff may end at bottom edge. Crisp pixel-art clusters, atmospheric blue/lavender reduced contrast, reference-matching fantasy game art. Absolutely NO sky, moon, stars, clouds, background mountains, big trees, grassy ground plane, dirt road, characters, interface, letters, frame, or labels. Every empty area and all bridge arches must be real transparent alpha. This is a mid-distant landmark to composite over a separate sky/mountain layer, not a complete scenic painting.

### woodland.png

Transparent background: true.

Use case: stylized-concept. Asset type: transparent midground FOREST EDGE strip for a horizontally scrolling 2D pixel-art RPG. Image 1 is style reference only. Very wide 1536x512 panorama. A long natural uneven silhouette of dark blue-green pines, low shrubs, a few worn low stone walls, occasional very short broken wooden fence and warm amber torch. Continuous horizontal forest undergrowth reaches the bottom edge. Tall trees are scattered sparingly, leaving lower gaps to see distant scenery. Pixel clusters with readable sharp leaves and moss, moonlit cool highlights, olive grass, dark teal shadows. Match the reference's detailed hand-painted pixel style. Keep left and right border heights/color compatible for repeating. Genuine transparent alpha everywhere above and between the trees. No sky, mountains, castle, clouds, moon, distant buildings, battlefield floor, broad perspective road, characters, UI, text, frame, or white matte. A side-on roadside band, not a standalone island. All bushes and fence bases sit at the same horizontal baseline.

### road.png

Transparent background: false.

Use case: stylized-concept. Asset type: opaque horizontally repeating BATTLEFIELD GROUND layer for a 2D side-scrolling pixel-art fantasy RPG. Image 1 is style reference only. Wide 1536x768 landscape texture. Show ONLY a broad dusty weathered stone road/clearing under cool moonlight, seen from a slightly elevated side view like the lower battlefield in the reference. The flat fighting lane extends from left to right across the entire image, not away into the distance. The topmost 8 percent is a dark rough grassy dirt verge; the remaining 92 percent is quiet taupe gray earth with subtle muted blue shadows, sparse small irregular flat flagstones and tiny grass tufts. Open playable space with restrained contrast and evenly scattered details. No dominant diagonal lines or central vanishing point. Left and right edges must tile seamlessly and share matching terrain colors all the way down. Crisp deliberate pixel clusters, same Windridge palette but less visual noise behind characters. No sky, distant scenery, hills, tall plants, towers, fence, props, trees, castle, mountains, characters, UI, text, frames or transparent areas. The ground fills the whole image.

### foreground.png

Transparent background: true.

Use case: stylized-concept. Asset type: transparent NEAR FOREGROUND strip for a 2D horizontally scrolling pixel-art fantasy RPG. Image 1 is a style reference only. Wide panoramic 1536x512. A LOW continuous border of dark navy mossy slate rocks, sparse sword ferns, a few olive grass tufts, with cool moonlit rims. All vegetation should be confined to the bottom 40 percent of the image; at least the upper 60 percent is completely empty transparent alpha. Match crisp pixel clusters in the reference. Large simple darker shapes and few highlights, silhouettes stronger than detail. Extend the natural rocks/soil base from left edge to right edge with compatible matching ends for a horizontal loop. The very bottom edge is filled with dark rock and undergrowth. No tall trees or arch framing, no entire landscape, no ground road surface, no sky, castle, moon, characters, text, UI, label or white matte. Actual transparent background above the low foliage and between fronds. Foreground plants must not obstruct the actors.

