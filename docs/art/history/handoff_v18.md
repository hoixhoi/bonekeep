# BONEKEEP v18.0.0-test1 handoff

User selected **v17 + v18** from the staged presentation plan. Implemented on the complete v15 archive. No v16 warning UI redesign, v19 additional 3D response set, or v20 Boss/camera/Perfect cinematic work. No gameplay video. Keep existing v7-restored assets and the first four original heroes.

## Entry point and changes

Open project.godot using Godot 4.7.2. F5 → TEST STAGE 1 → ENTER BATTLE → START JOURNEY. Only `reaction_battle.gd` is extended; other stages continue using unchanged `battle.gd` and `fighter.gd`.

- `reaction_motion.gd` computes visual foot-anchored lean/scale for original heroes and non-boss enemies. Actual gameplay positions and release timing remain authoritative.
- `reaction_effects_3d.gd` owns two transparent orthographic SubViewports with real curved shield, torus and shattered-ring meshes. Four-event cap, short lifetimes, idle updates disabled. No independent process/wall clock; battle tick supplies pause/x2.
- Guard success follows the protected actor. Disrupt records the visible cast point before knockdown and shatters there. The Wizard staff beam shares that endpoint.
- `_break_threat` captures the displayed windup foot before clearing the special pose, then retains it for Disrupt retreat. This removes a small origin jump while preserving the requested double displacement.
- Existing response-right input, warning/success text/layout, damage/charges/cooldowns, original textures, campaign rules and save schema remain intact.

## Position rules to preserve

Failed hero and Disrupt monster knockdown displacement is **actual world movement** over the existing 0.16-second retreat, not a rendering offset. Never tween back to the old origin. Fallen/rising actors are excluded from ally separation, then resume walking from their landing. Party Sidestep remains its existing temporary retreat/return and must not cancel another hero's paid spell. Death supersedes reaction poses; Recover revives where the visible body lies.

## Verification

Five selected suites: 263 assertions PASS. Three normal-wave transitions: 2,796 eligible movement samples, zero frozen. Renderer stills use OpenGL Compatibility with Mesa llvmpipe. See VALIDATION.md and docs/qa/v18 for scope/limitations. Old visual-only recoil and return-to-origin tests were corrected to v15 semantics.

Re-run the targeted command in README.md. The full runner defaults to all nine suites; the other four suites were not re-executed for this focused release. Do not describe historical logs as current checks.

## Next work only if requested

Phone/tablet profiling of the two transparent 3D passes, then selected v16/v19/v20 scope. Do not replace character art or expand the current task without user direction.
