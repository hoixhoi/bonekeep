# BONEKEEP v23.0.0-test1 handoff

User requested wolf animation and 3D VFX matching the supplied six-second video,
working on branch `v23` created from the imported v20 project. Visual reference:
orange/gold ground seals, growing fire vortex, embers, crouch/snarl and outward
release. Scope is Fenfang and the ordinary Stage 1 wolf. See
`docs/wolf_presentation_v23.md` for reference provenance, timing and architecture.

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
  the actual release event. All 141 meshes are cached; no new viewport is created.
- `reaction_battle.gd`: syncs fire from the current wolf's real special state,
  releases on the actual attack event, cancels on Disrupt/death/reset/results.
  The short release residue coexists with Guard/Sidestep feedback.
- Pause, Perfect hold and x2 use the existing clocks. Reduce Motion retains a
  static ground cue and neutral body transforms. VFX clips to the battlefield.
- `reaction_effects_3d.gd` now keeps shared views active while wolf fire is visible.
  The old restart check recognises the hidden fixed-size wolf mesh cache.
- Version markers advance to 23.0.0-test1. Save schema remains unchanged.

## Verification and artifacts

See current `VALIDATION.md`, `docs/qa/v23`, and actual OpenGL stills under
`previews/v23`. New checks cover lifecycle, clocks, four attack moves, geometry
bounds, ordinary wolves, visual-skin scope and enabled/disabled combat outcomes.
Prior v20 handoff and validation are retained in `docs/art/history/`.

No new source sprites, catalog changes, audio, gameplay recordings, exported
builds or ZIP package were produced. `MANIFEST.json` still inventories the v20
ZIP; regenerate with the project packager only when producing a new ZIP.

## Preserve

Keep the existing combat values and Boss cycle, right-side responses, automatic
targeting, warnings/success cues, doubled recoil and movement from the landing
point. Shared battle.gd/Fighter/rules and the other campaign stages are unchanged.
Use Godot 4.7.2 Compatibility. Mobile/Web performance and exports are not validated.
