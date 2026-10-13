# v23.0.0-test1 validation

Godot **4.7.2.stable.official.ed1daf0bf**, isolated temporary save profiles.

## Automated checks — 491 assertions PASS

| Suite | Assertions | Coverage |
|---|---:|---|
| wolf_presentation_v23_check | 115 | Four wolf windups/releases, per-move fire bursts, moving plume geometry, full mesh/shader pause and Perfect snapshots, reduced-motion hiding, visual-skin scope, cleanup, fixed 141-mesh allocation, shared viewports, eight enabled/disabled combat comparisons. |
| boss_presentation_v20_check | 60 | Existing cinematics, live holds, input buffers, full Auto/manual comparisons, camera/motion bounds. |
| response_effects_v19_check | 53 | Existing response effects, anchors, caps and clocks. |
| reaction_presentation_check | 36 | Guard/Disrupt geometry and motion; reset clears transient events and hides cached wolf geometry. |
| reaction_animation_check | 83 | Recoil, death/revive, original landing and viewport behavior. |
| reaction_ui_check | 35 | Warning/NOW/success and skill control behavior. |
| reaction_check | 32 | Damage/charges, Boss cycle and complete trial outcomes. |
| travel_response_check | 77 | Doubled retreat and continued travel from actual landing positions. |

Logs and machine-readable results: `docs/qa/v23/`. Reproduction commands are in
`docs/wolf_presentation_v23.md`. The existing v20 check verifies full-stage
Auto/manual outcomes with cinematics enabled/disabled; the new suite compares
all four wolf moves, both unanswered and correctly answered, with fire enabled
and disabled. These comparisons preserve HP, responses, resources, timing and
logical positions.

## Rendered evidence

Twenty-one actual 864×1536 OpenGL Compatibility PNGs under `previews/v23/` cover
charge growth, four attack releases and later fire accents, enraged flame plumes,
ordinary wolf, successful Disrupt, Perfect Guard, Reduce Motion and pause. `capture_results.json` records the camera and
unit-position restoration checks. Renderer: Mesa 25.0.7 llvmpipe (LLVM 19.1.7).
The capture fixture uses known positions to inspect the presentation independently
of battle progression. No gameplay video was recorded.

## Asset integrity and limits

`python3 tools/build_assets.py --check` passes: 25 actors, 334 source frames,
16 skills, 8 portraits and 14 environment layers. Original assets and catalog
are unchanged. `git diff --check` passes. The original v20 report is preserved
at `docs/art/history/validation_v20.md`.

Targeted Stage 1 desktop checks and software-rendered stills establish behavior
and appearance; phone/tablet GPU performance, mobile/Web exports and sustained
device performance have not been measured. The provided video's visual sequence
is adapted to existing combat windows; it is not frame-for-frame video playback.
`MANIFEST.json` describes the original v20 ZIP; no v23 ZIP was packaged.
