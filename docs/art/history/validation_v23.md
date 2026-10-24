# v23.0.0-test1 validation

Godot **4.7.2.stable.official.ed1daf0bf**, Compatibility renderer, isolated
temporary save profiles. This v23 branch integrates the v21 Boss effects from
`main`. Historical v20/v21 reports are retained in `docs/art/history/`.

## Integrated automated checks — 605 assertions PASS

All ten suites pass on the combined v23 branch with the v21 Boss effects.
Machine-readable results are recorded in `docs/qa/v23/test_results.json`.

| Suite | Assertions | Coverage |
|---|---:|---|
| wolf_awakening_v23_check | 47 | Actual below-40% threshold, cinematic pose purity, cinematic/combat clocks, pause/Perfect/x2, persistent aura, reduced-motion geometry, scope, death/reset/results, shared rendering and natural Auto enabled/disabled parity. |
| wolf_presentation_v23_check | 123 | Four wolf windups/releases, per-move fire bursts, moving plume geometry, full mesh/shader pause and Perfect snapshots, reduced-motion hiding, visual-skin scope, cleanup, fixed 209-mesh allocation, shared viewport quality/cleanup with v21 warnings and Guard feedback, eight enabled/disabled combat comparisons. |
| boss_effects_v21_check | 59 | Shared warning/NOW and availability, warning render budget, actual Boss Perfect contact, deduplication, clocks, enrage burst/aura, reduced motion, alpha-clipped crack cache, cleanup, resource bounds and natural Auto/manual on/off equality. |
| boss_presentation_v20_check | 60 | Existing cinematics, live holds, input buffers, full Auto/manual comparisons, camera/motion bounds. |
| response_effects_v19_check | 53 | Existing response effects, anchors, caps and clocks. |
| reaction_presentation_check | 36 | Guard/Disrupt geometry and motion; reset clears transient events and hides cached wolf geometry. |
| reaction_animation_check | 83 | Recoil, death/revive, original landing and viewport behavior. |
| reaction_ui_check | 35 | Warning/NOW/success and skill control behavior. |
| reaction_check | 32 | Damage/charges, Boss cycle and complete trial outcomes. |
| travel_response_check | 77 | Doubled retreat and continued travel from actual landing positions. |

Integrated v23 logs and machine-readable results: `docs/qa/v23/`. Integrated
reproduction commands are in `README.md`; wolf-specific commands are in
`docs/wolf_presentation_v23.md`. The existing v20 check verifies full-stage
Auto/manual outcomes with cinematics enabled/disabled; the new suite compares
all four wolf moves, both unanswered and correctly answered, with fire enabled
and disabled. The awakening suite also runs natural Auto battles through the real
enrage threshold with wolf effects enabled/disabled: both finish in 5,580 frames,
with 1,379 party HP, three stars and 144 earned coins. These comparisons preserve
HP, responses, resources, timing and logical positions.

## Integrated rendered evidence

Eight actual 864×1536 OpenGL Compatibility PNGs under
`previews/v23/awakening/` cover ignition, howl, outward sweep, persistent aura,
coexisting Slam warning/fire, pause, Reduce Motion and death. All eight pass
world-position restoration, expected awakening state and render-camera anchor
checks, including the existing awakening camera shake. The final wider flames,
molten fissures and travelling arcs were recaptured; the 47-assertion awakening
suite also passed again after that visual refinement.

Twenty-one actual 864×1536 OpenGL Compatibility PNGs refreshed after integration under `previews/v23/` cover
charge growth, four attack releases and later fire accents, enraged flame plumes,
ordinary wolf, successful Disrupt, Perfect Guard, Reduce Motion and pause. `capture_results.json` records the camera and
unit-position restoration checks. Renderer: Mesa 25.0.7 llvmpipe (LLVM 19.1.7).
The capture fixture uses known positions to inspect the presentation independently
of battle progression. No v23 gameplay video was recorded.

Twelve v21 PNGs under `previews/v21/` cover warning/readiness, Perfect contact
and shockwave, enrage/death, and reduced motion. Their original software-rendered
frame observations and video provenance remain in the archived v21 report.
The refreshed v23 captures verify simultaneous wolf fire, warning rings, Perfect
Guard shields and enrage cracks. All 21 camera/unit-position restoration checks
pass. The historical v21 frame timings do not measure this combined renderer.

## Asset integrity and limits

After integration, `python3 tools/build_assets.py --check` passed for 25 actors,
334 source frames, 16 skills, 8 portraits and 14 environment layers;
`git diff --check` also passed. Original sprites
and catalog are preserved; v21 body cracks are runtime alpha-clipped overlays.

Targeted Stage 1 desktop checks and software-rendered stills establish behavior
and appearance; phone/tablet GPU performance, mobile/Web exports and sustained
device performance have not been measured. The provided video's visual sequence
is adapted to existing combat windows; it is not frame-for-frame video playback.
`MANIFEST.json` describes the original v20 ZIP; no v23 ZIP was packaged.
