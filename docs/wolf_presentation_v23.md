# v23 wolf animation and fire presentation

The user supplied `grok-video-72806b28-ad04-40f4-8ffe-3c858b1551b0.mp4`
(384×768, 24 fps, 6.04 seconds; SHA-256
`02679bdd997f046d07a04d6cc3f78ce10b0effd6b670b31a04260e63d5dc94e4`). Its visual reference is a crouching/snapping purple
wolf inside orange/gold ground seals, growing tilted fire rings, rising embers,
and an outward fire burst. The reference is visual input, not gameplay instructions.
The source video is not included in Git.

## In-game sequence

Both Fenfang and the ordinary Stage 1 wolf use this presentation. The six-second
reference charge is fitted to the existing move windows: Slam/Rend 1.8 s,
Howl 2.15 s, Pounce 1.65 s, with the original enrage multiplier. There is no
additional delay between the warning, player response and damage release.

- **Anticipation:** the planted wolf lowers its chest and shifts weight back;
  orange ground seals and tilted fire ribbons gather around it.
- **Charge:** the rings grow, the neck/chest flex locally, and embers climb in
  depth. Slam rises into a snarl, Howl raises its head, Pounce remains coiled,
  and Rend leans forward.
- **Release:** the existing damage event starts a brief lunging pose and an
  outward 0.62 s fire burst. Pounce adds a short visual lift. Guard/Sidestep
  soften the outgoing burst; Disrupt cancels the charge immediately.
- **Recovery:** the wolf returns through the crouch to its standing pose;
  death, reset and results remove any lingering fire.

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

Pause and Perfect hitstop freeze the charge and residue. ×2 uses the existing
simulation speed. Reduce Motion retains a static ground seal, with neutral body
transforms and no moving fire or embers. The effect shader fades at battlefield
boundaries so attack instructions and bottom controls remain readable.

## Verification

```sh
python3 tools/build_assets.py --check
python3 tools/run_checks.py --godot /absolute/path/to/godot --output docs/qa/v23 \
  --suite wolf_presentation_v23_check --suite boss_presentation_v20_check \
  --suite response_effects_v19_check --suite reaction_presentation_check \
  --suite reaction_animation_check --suite reaction_ui_check \
  --suite reaction_check --suite travel_response_check
```

The runner isolates saves. For still previews, use a graphical display and a
temporary XDG profile, then run Godot with
`--path . --rendering-method gl_compatibility --audio-driver Dummy --script res://tools/capture_wolf_presentation_v23.gd`.
That tool saves actual renderer images and camera/position checks to `previews/v23`.
See `VALIDATION.md` for executed checks and current limits.
