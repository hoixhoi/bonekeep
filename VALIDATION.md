# v24.0.0 validation

Godot **4.7.2.stable.official.ed1daf0bf**, Compatibility renderer, isolated temporary
XDG save profiles. The complete final runner passed all **1,847 assertions in
15 suites**. Machine-readable results and per-suite logs are in `docs/qa/v24/`.

| Suite | Assertions | Result |
|---|---:|---|
| animation_check | 726 | PASS |
| reaction_animation_check | 83 | PASS |
| reaction_ui_check | 35 | PASS |
| reaction_check | 32 | PASS |
| campaign_check | 44 | PASS |
| gameplay_check | 45 | PASS |
| crystal_check | 67 | PASS |
| travel_response_check | 77 | PASS |
| reaction_presentation_check | 36 | PASS |
| response_effects_v19_check | 53 | PASS |
| boss_presentation_v20_check | 60 | PASS |
| boss_effects_v21_check | 59 | PASS |
| wolf_presentation_v23_check | 123 | PASS |
| wolf_awakening_v23_check | 47 | PASS |
| campaign_reactions_v24_check | 360 | PASS |

## Campaign coverage

The 360 new campaign assertions check all authored routes/waves and original
enemy/Boss source stats; all eight hero identities and reordered parties;
right-side keyboard/touch responses; ordinary skill costs and upgraded response
values; missing or downed providers; reset, pause, options and save persistence.
All twelve normal stages complete through the real menu, stars, reward and
unlock flow with a permanently upgraded party. Those Auto runs establish
integration for the tested configurations, not unupgraded balance.

Later Boss payloads are compared against the legacy controller in normal and
enraged states: immediate HP, roots, Boss position/wards, and projectile targets,
damage and positions. Actual Guard/Sidestep/Disrupt tests check mitigation and
cancellation, including protection surviving projectile flight. Wrong Guard
retains unguardable spell statuses; actual projectile hits open recovery and
failed-knockdown windows. Wound ticks do not overwrite the original recovery
loss. Multi-wolf checks keep fire attached to its owner through release and
unrelated death/interruption.

Existing trial/presentation fixtures retain their historical behavior. Menu
assertions intentionally adopt campaign parties/upgrades/options and every
normal stage now starts at its response briefing. The shared base projectile
hit hook defaults to the original damage behavior; legacy gameplay, cave skills,
assets and movement suites pass.

## Rendered evidence

Seven actual 864 × 1536 OpenGL Compatibility PNGs in `previews/v24/` cover the
reordered new-hero briefing, Stage 2 mixed wave, Shardbreaker warning and actual
Perfect Guard, Regent intro/enrage, and a three-star victory/menu reward.
Every camera/unit restoration assertion passes. Captures were inspected at
native size. `capture_results.json` labels the deterministic fixtures and
`docs/qa/v24/render_capture.log` records the Mesa llvmpipe rendering session
with no script/runtime errors. These are rendered fixtures, not full-playthrough
recordings or hardware performance measurements.

## Asset integrity and reproduction

`python3 tools/build_assets.py --check` passes: 25 actors, 334 source frames,
16 skills, 8 portraits and 14 environment layers. Original image/catalog data
is unchanged. `git diff --check` passes. Historical v23 validation and handoff
are preserved in `docs/art/history/`.

```sh
python3 tools/run_checks.py --godot /absolute/path/to/godot --output docs/qa/v24
python3 tools/build_assets.py --check
```

Open the project in Godot once to import assets before running CLI checks on a
fresh checkout. Graphical fixture reproduction is documented in
`docs/campaign_reactions_v24.md`. No mobile/Web export, device performance test,
new gameplay video or ZIP was produced. `MANIFEST.json` still describes the
original v20 ZIP. v24 changes campaign special timing and balance; the source
HP/basic damage, later Boss payload coefficients and progression remain retained.
