# BONEKEEP v21.0.0-test1 handoff

User selected **Ok, do** after the V21 Boss VFX implementation plan. Baseline: the existing complete V20 Git import (`fe4d35a`). Scope: Stage 1 Fenfang warning, Perfect Guard contact, enrage aura/cracks/HUD. The three mockup columns are states within the existing portrait battle, not a new layout.

## Implementation

- `reaction_battle.gd` snapshots the existing combat hint once before world drawing. Warning geometry, Guard readiness/NOW and prompts share that state. Only slam/rend receive the Guard warning. Existing unavailability/active states remain authoritative.
- `reaction_effects_3d.gd` has one persistent front/rear warning slot outside the four response-event slots. Four cached meshes form perspective rings and raised rails. The same two existing SubViewports use half resolution/no MSAA for warning-only rendering, restoring original quality for response events and stopping when empty.
- Boss Perfect Guard alone enables the cached curved-shield hex pattern. `reaction_effects_2d.gd` adds one threat-keyed 0.48 s contact/shockwave event, with sparks ending at 0.27 s; the original shield lifetime remains 0.62 s. Pressing Guard alone never creates success VFX.
- `boss_effects.gd` is a presentation-only RefCounted controller: world-foot charge arcs, deterministic low-density enrage aura/ground cracks, real-time burst sampled from the existing enrage shot, and fixed HUD accents. Body cracks are cached per-pose textures clipped to the original sprite alpha and drawn with the exact sprite transform; source PNGs are untouched.
- Simulation VFX follow Pause/x2/Perfect hold. Awakening uses V20's 0.85 s real-time shot while combat is frozen. Reduce Motion keeps static readable cues, removes flowing arcs/aura, flying sparks/debris and shockwave expansion.
- Warning clears on release/cancellation/death. Boss death/reset/loss/results clear persistent/contact VFX. Caches are bounded by Fenfang's original ten poses and four warning meshes. No added damage/RNG/positions/rewards, viewport, HDR bloom, audio or save fields.

## Verification

**435 assertions PASS** across eight suites on Godot 4.7.2; 59 new checks cover V21. Natural full Stage 1 Auto/manual pairs with V21 on/off and V20 on in both match HP, responses, cycle, timing, stars and earned coins exactly. Original 376 checks still pass.

Twelve real OpenGL Compatibility PNGs in `previews/v21` cover warning/readiness, contact/shockwave, enrage/death and reduced motion. All confirm camera/position restoration. Same-scene 30-frame software-rendering observations are recorded in capture JSON and `VALIDATION.md`; warning-only resolution was reduced after the first observation showed high cost. Hardware/mobile/Web behavior remains unmeasured.

Assets/generated source consistency passes; baseline preservation evidence is under `docs/qa/v21`. V20 handoff and validation are archived under `docs/art/history`. No new ZIP; `MANIFEST.json` still inventories the original V20 package. The user subsequently requested a video demo: `tools/record_boss_effects_v21.gd` records real battle effects from a scripted showcase with two actual Perfects, enrage and death; `recordings/bonekeep-v21-boss-effects-demo.mp4` adds chapter labels and a slow-motion replay. Video event/encoding evidence lives under `docs/qa/v21`. Recordings remain untracked.

## Preserve and rerun

Preserve combat values, fixed Boss cycles and 40% enrage, right-side responses, automatic targeting, visible warnings/success, doubled real retreat and walking from actual landing positions. Retain V20 intro/enrage/defeat, camera restoration, Perfect whole-frame holds and input revalidation. Stages 2–12 use the unmodified shared battle controller.

Run the eight suites listed in `VALIDATION.md` with `tools/run_checks.py`, plus `tools/build_assets.py --check`. `tools/capture_boss_effects_v21.gd` needs a graphical display and Compatibility renderer; it writes PNGs and desktop frame observations. Record/upload video only if requested. When a ZIP is requested, regenerate package metadata through the packaging tool.
