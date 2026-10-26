# Additional walking poses

These nineteen unmodified image-generation outputs provide two distinct passing
poses for each Inferno Bastion and Sky Ruins actor. The source character atlas
was supplied to image generation as the identity, equipment, facing, palette and
pixel-style reference. Heroes face right; enemies and bosses face left. Flying
and non-legged actors receive distinct wing, gyroscope-ring, or spiral motion.

The requested arrangement was two separate poses in one horizontal row with a
transparent background, consistent body scale and ground/hover baseline. No
pose was created by mirroring, translating or deforming an existing frame.
Original source images remain in place. The manifest records the image-generation
output filename, raw image hash, reference path/hash, explicit integer crop
windows, foot anchors and uniform scaling to the actor's native dimensions.

Both complete silhouettes were visually reviewed in every output. Crops use an
actual clear column between poses rather than assuming the halfway point is a
safe boundary. This matters for Lava Slime's wider compressed pose. The asset
packing tool adds the final atlas gutters; these raw outputs are retained intact.

Insertion order is original walk frame 2, new passing A, original walk frame 3,
new passing B. The manifest's frames are in passing A/B order.

The packed contact-sheet review corrected Inferno body scales against the
original walking artwork, excluding transparent source margins and extended
wings, weapons, or effects. New-frame pivots retain the original walking body's
average horizontal offset and visible-foot gap. The manifest records these
reviewed scale factors and anchor measurements. Connected-component measurement
is used only to locate the body for alignment; detached artwork is retained.
