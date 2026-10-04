# BONEKEEP v20.0.0-test1 handoff

User selected **Do v20**. Baseline: complete v19 ZIP, SHA-256 `564240fedf1d2174f8206f78e044204782fdc00bc908272fcccced5f668c31db`. Prior version records identify v20 as Boss/camera/Perfect presentation. Only Stage 1 Fenfang and the original four heroes are affected.

## Implementation

- `boss_presentation.gd`: one bounded intro/enrage/defeat shot, one 70 ms Perfect hold, capped deterministic horizontal shake, once-per-Boss event keys and foot-anchored Boss motion. It never owns damage, RNG, positions or rewards.
- `reaction_battle.gd` starts effects from actual spawn/enrage/success/death. Its new _process finishes the current original simulation frame before holding whole subsequent frames, with no catch-up. The stepping_combat guard preserves Auto and other releases in that same frame.
- Intro 1.25 s and enrage 0.85 s freeze complete combat. Defeat 0.95 s is nonblocking and coexists with the original 1.15 s finishing. Presentation timers use real playback time, unaffected by x2 and frozen by pause.
- Perfect input buffer: last slot per hero, normal revalidation/cost on resume; reject pause/cutscene presses; clear on reset, Boss death, loss/results.
- Render-only shake: _draw_world saves logical camera and applies the offset for world/actors/projectiles/FX; _draw_top restores it before HUD. Do not use that temporary render camera in asynchronous gameplay callbacks. Captures assert logical camera and unit-position restoration.
- Reduce Motion removes shake, hitstop, body transforms and intro slide, retaining safe static title cues. Existing v19 Reduce Motion behavior remains.
- Shared battle.gd, Fighter, rules, catalog, original art and v19 FX files are unchanged. Progress only advances RELEASE_VERSION; save schema is unchanged.

## Verification

**376 assertions PASS** across seven selected suites. Legacy fixtures disable the new presentation clock because their fixed durations measure simulation seconds. The new 60-check suite covers live holds and full Auto/manual runs with presentation on/off: same HP, responses, move history, stars and simulated duration; only intentional held frames extend playback.

Twelve real OpenGL Compatibility PNGs cover arrival/pause, enrage, four windups, Perfect, defeat/results and Reduce Motion, with render-state restoration checks. Asset/source preservation evidence is under docs/qa/v20. Previous QA is historical.

Phone/tablet hardware FPS and mobile/Web exports remain unmeasured. No v20 video was requested. The prior v19 video is separate; its Drive upload was blocked pending explicit video-upload approval, so do not upload it silently.

## Preserve

Keep 2x actual knockdown retreat and v15 rise/walk-from-landing behavior. Sidestep must preserve paid ally casts. Responses stay on the right, targeting stays automatic, warnings and success remain visible. Preserve original art, v19 effect layering/caps, fixed Boss cycle and enrage values. Do not add sound/music, v16 UI or tutorial waves without selection.
