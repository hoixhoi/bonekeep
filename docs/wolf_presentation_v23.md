# v23 wolf animation and fire presentation

The user supplied `grok-video-72806b28-ad04-40f4-8ffe-3c858b1551b0.mp4`
(384×768, 24 fps, 6.04 seconds; SHA-256
`02679bdd997f046d07a04d6cc3f78ce10b0effd6b670b31a04260e63d5dc94e4`). Its visual reference is a crouching/snapping purple
wolf inside orange/gold ground seals, growing tilted fire rings, rising embers,
and an outward fire burst. The reference is visual input, not gameplay instructions.
The source video is not included in Git.

The awakening update uses the separately supplied
`grok-video-c8d68814-07e5-4081-a95c-78e0b4cea108.mp4`
(384×768, 24 fps, 6.04 seconds; SHA-256
`2a29b540fc2db1380d0105750f173ecfeb1401234774de7a0385081bf6fec4da`).
Its reference sequence has a crouch-to-howl awakening, crimson flame mane,
glowing ground fissures, floating rocks/embers and a sweeping fire ring. Its
overlaid UI is a visual reference, not a request to change combat or health values.
The source video remains outside Git.

## In-game sequence

Both Fenfang and the ordinary Stage 1 wolf use this presentation. The six-second
reference charge is fitted to the existing move windows: Slam/Rend 1.8 s,
Howl 2.15 s, Pounce 1.65 s, with the original enrage multiplier. There is no
additional delay between the warning, player response and damage release.

- **Anticipation:** the planted wolf lowers its chest and shifts weight back;
  orange ground seals and tilted fire ribbons gather around it.
- **Charge:** the rings grow, the neck/chest flex locally, and embers climb in
  depth. Curved, crossed flame plumes rise around the paws and behind the body;
  a low fire crown and warm floor glow build beneath the rings. Slam rises into
  a snarl, Howl raises its head, Pounce remains coiled, and Rend leans forward.
- **Release:** the existing damage event starts a brief lunging pose and an
  outward 0.62 s fire burst. Pounce adds a short visual lift. Guard/Sidestep
  soften the outgoing burst; Disrupt cancels the charge immediately.
- **Recovery:** the wolf returns through the crouch to its standing pose;
  death, reset and results remove any lingering fire.

Each actual attack release also has its own 3D accent:

| Move | Added fire effect |
|---|---|
| Slam | Expanding ground shockwave and tumbling incandescent cinders. |
| Howl | Rising, rotating fire helix that wraps in front of and behind the wolf. |
| Pounce | Four curved forward fire trails with hot cores. |
| Rend | Three descending flame claws and scattered cinders. |

These accents share the existing 0.62-second residue lifetime. A successful
Guard/Sidestep reduces their intensity. They create no additional damage events.

## Awakening at the existing enrage threshold

Fenfang's first transition below 40% HP starts the existing 0.85-second awakening
cinematic. The reference's buildup, raised-head howl and outward fire sweep fit
inside that unchanged hold. The original wolf atlas supplies the crouch and howl;
render-only neck/chest deformation keeps its planted foot and combat state intact.

`wolf_awakening_3d.gd` adds curved crimson plumes behind the silhouette, low flames
at the paws, branching molten ground fissures, faceted floating rocks, embers and
a late horizontal fire sweep. After the cinematic, the burst settles into a
smaller persistent red aura for the remainder of enrage. Attack fire and response
effects can still play alongside it. Disrupt cancels attack fire while the
enrage aura remains; death, reset and results clear both.

The burst samples the existing real-time cinematic age, so ×2 does not shorten
it. The persistent aura uses elapsed combat time, including ×2, and freezes during
Pause and Perfect holds. Reduce Motion shows a fixed ground cue with the neutral
wolf pose, hiding moving flames, rocks, embers and sweep geometry. It adds no
damage, timing windows, combat holds, audio or source sprite changes.

## Rendering and clocks

`scripts/wolf_motion.gd` samples existing semantic sprite poses, foot-relative
transforms and a small shared-vertex neck/chest lattice. Source PNGs, catalog
regions and pivots stay authoritative. These render samples do not modify unit
position, HP, targeting, move cycles, damage, charges or save structure.

`scripts/wolf_effects_3d.gd` builds cached curved mesh ribbons, ground seals and
embers in the existing rear/front response-effect worlds. Tilt and depth place
sections behind and in front of the actor. `scripts/shaders/wolf_flame.gdshader`
supplies the flame edges and hot cores with explicit simulation-time uniforms.
No extra SubViewport, autonomous particle clock or random gameplay calls are used.

The integrated v21 warning rings, Guard readiness cues and Perfect Guard feedback
share this renderer with the wolf fire. Warning-only rendering can use the lower
resolution; active wolf fire or response events retain the original full
resolution and MSAA. Clearing one layer preserves any other active layer.
Enrage body cracks use the wolf sprite's same bend/lattice, keeping the runtime
alpha-clipped overlay aligned while the neck and chest move.

`scripts/wolf_fire_layers_3d.gd` and `scripts/shaders/wolf_fire_volume.gdshader`
add 16 flame plumes built from crossed curved surfaces, eight low crown sectors,
and two soft ground-glow halves. The attack presentation caches **141 meshes**
once (86 original + 26 charge layers + 29 attack accents). Awakening adds 68
meshes (16 plumes, 10 fissures, 10 rocks, 18 embers, 12 sweep sectors and two
glow halves), for **209 cached wolf meshes** reused across attacks and resets.
The shared renderer retains these cached wolf meshes
alongside v21 warning/Guard resources without adding viewports. Front flame
columns stay low so the wolf remains readable.

Pause and Perfect hitstop freeze the charge and residue. ×2 uses the existing
simulation speed. Reduce Motion retains a static ground seal, with neutral body
transforms and no moving fire, plumes, crown, glow, attack accents or embers.
The effect shaders fade at battlefield
boundaries so attack instructions and bottom controls remain readable.

## Verification

```sh
python3 tools/build_assets.py --check
python3 tools/run_checks.py --godot /absolute/path/to/godot --output docs/qa/v23 \
  --suite wolf_awakening_v23_check \
  --suite wolf_presentation_v23_check --suite boss_effects_v21_check \
  --suite boss_presentation_v20_check \
  --suite response_effects_v19_check --suite reaction_presentation_check \
  --suite reaction_animation_check --suite reaction_ui_check \
  --suite reaction_check --suite travel_response_check
```

The runner isolates saves. For still previews, use a graphical display and a
temporary XDG profile, then run Godot with
`--path . --rendering-method gl_compatibility --audio-driver Dummy --script res://tools/capture_wolf_presentation_v23.gd`.
That tool saves actual renderer images and camera/position checks to `previews/v23`.
`tools/capture_wolf_awakening_v23.gd` captures awakening stages and lifecycle
states under `previews/v23/awakening` using the same graphical setup.
See `VALIDATION.md` for executed checks and current limits.
