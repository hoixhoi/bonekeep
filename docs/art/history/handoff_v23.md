# BONEKEEP v23.0.0-test1 handoff

User requested wolf animation and 3D VFX matching the supplied six-second video,
working on branch `v23` created from the imported v20 project. Visual reference:
orange/gold ground seals, growing fire vortex, embers, crouch/snarl and outward
release. Scope is Fenfang and the ordinary Stage 1 wolf. See
`docs/wolf_presentation_v23.md` for reference provenance, timing and architecture.
The branch also integrates the v21 Boss effects from `main`; their original
handoff and validation are preserved verbatim in `docs/art/history/handoff_v21.md`
and `docs/art/history/validation_v21.md`.

Follow-up reference `grok-video-c8d68814-07e5-4081-a95c-78e0b4cea108.mp4` requests
the same red 3D fire during awakening: a howl, molten fissures, floating rocks and
an outward sweep. This update follows merged PR #2 on `v23`; the source video
remains outside Git. Reference dimensions/hash are in the wolf presentation doc.

## Implementation

- `wolf_motion.gd`: render-only pose progression, foot-relative body weight,
  local neck/chest deformation, and short release/recovery. Uses original wolf
  atlas pixels, regions and anchors.
- `wolf_effects_3d.gd` and `shaders/wolf_flame.gdshader`: cached 3D flame ribbons,
  tilted ground seals and embers sharing the two existing response SubViewports.
  Explicit simulation time drives every shader and mesh animation.
- Additional fire: `wolf_fire_layers_3d.gd` / `wolf_fire_volume.gdshader` add
  curved rising plumes, a ground fire crown and floor glow. The main wolf renderer
  now adds Slam shockwaves/cinders, a Howl helix, Pounce trails and Rend claws on
  the actual release event. All 141 attack meshes are cached; no new viewport is created.
- `reaction_battle.gd`: syncs fire from the current wolf's real special state,
  releases on the actual attack event, cancels on Disrupt/death/reset/results.
  The short release residue coexists with Guard/Sidestep feedback.
- Pause, Perfect hold and x2 use the existing clocks. Reduce Motion retains a
  static ground cue and neutral body transforms. VFX clips to the battlefield.
- `reaction_effects_3d.gd` now keeps shared views active while wolf fire is visible.
  Warning-only rendering retains its reduced resolution; wolf fire and response
  events keep the original full resolution/MSAA. Reset retains the hidden, bounded
  wolf mesh cache while clearing warnings and transient response events.
- Integrated v21: the shared combat hint drives Fenfang Slam/Rend ground
  warnings and Guard readiness/NOW. Boss Perfect Guard adds the cached hex shield
  plus contact sparks/shockwave only after an actual success. `boss_effects.gd`
  retains the enrage burst/aura, ground cracks, sprite-alpha-clipped body cracks
  and HUD accents. Warning, response and wolf layers share the existing two
  SubViewports and respect cancellation, cleanup, clocks and Reduce Motion.
  Enrage body cracks use the same wolf bend/lattice as the sprite, keeping the
  alpha-clipped overlay aligned throughout the new motion.
- Version markers remain 23.0.0-test1. Save schema remains unchanged.
- `wolf_awakening_3d.gd` adds a separate cached crimson layer for the existing
  below-40% enrage transition. The burst samples the unchanged 0.85-second
  cinematic; the persistent aura samples battle-clock elapsed time from its
  activation. Attack cancellation preserves the aura, while death/reset/results
  clear it. Pause and Perfect freeze it; Reduce Motion retains a static ground
  cue. Adds 68 meshes, for 209 cached wolf meshes total. Crouch/howl/settle poses use the same original atlas and neck lattice.

## Verification and artifacts

See current `VALIDATION.md`, `docs/qa/v23`, and actual OpenGL stills under
`previews/v23`. New checks cover lifecycle, clocks, four attack moves, geometry
bounds, ordinary wolves, visual-skin scope and enabled/disabled combat outcomes.
**605 assertions pass across all ten suites** on the integrated branch,
including 47 awakening checks, 123 wolf-attack checks and all 59 v21 Boss-effect
checks. Eight additional awakening PNGs verify visible stages, reduced motion,
cleanup and alignment with camera shake. The current
validation report records integration evidence and its remaining limits. Prior
v20/v21 handoff and validation are retained in `docs/art/history/`.

The v23 work produced no new source sprites, catalog changes, audio, gameplay
recordings, exported builds or ZIP package. The historical v21 report records
its separately requested video demo; recordings remain untracked. `MANIFEST.json`
still inventories the v20 ZIP; regenerate with the project packager only when
producing a new ZIP.

## Preserve

Keep the existing combat values, fixed Boss cycle and 40% enrage, right-side
responses, automatic targeting, warnings/success cues, doubled recoil and movement
from the landing point. Shared battle.gd/Fighter/rules and the other campaign stages are unchanged.
Use Godot 4.7.2 Compatibility. Mobile/Web performance and exports are not validated.

Run all ten suites listed in `README.md`, plus `tools/build_assets.py --check`.
The v23 wolf and v21 Boss capture tools require a graphical display and the
Compatibility renderer. Record/upload video only when requested.
