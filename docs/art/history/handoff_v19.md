# BONEKEEP v19.0.0-test1 handoff

Approved request: **Do v19**. Used complete v18.0.0-test1 as the baseline. Scope: remaining Stage 1 response effects for original Warrior/Wizard/Cleric/Ranger and this stage's enemies/Boss. No artwork replacements, new sounds/music, tutorial waves, v16 UI or v20 Boss/camera work. No gameplay video.

## Entry point and implementation

Godot 4.7.2 → project.godot → F5 → TEST STAGE 1 → ENTER BATTLE → START JOURNEY.

- `reaction_effects_2d.gd`: bounded world-space Sidestep snapshots/wind, one attack-empty whiff at the vacated target, one-shot landing dust/shock/debris. Actual snapshots replace v18's displaced copies of the current sprite. Max 12 events / 3 ghosts per hero; fixed lifetimes, battle clock only.
- `reaction_effects_3d.gd`: reused the existing two transparent passes and four-event cap. New Recover/Revive ground-seal halves, rising ring and six orbiting lights. Mint for healing; gold outer seal/glimmer for revival. Depth controls which pass owns a light.
- `reaction_battle.gd`: real successful dodge, positive HP restoration, and actual fall contact trigger effects. The first two have no success effects on button press. Recipient death removes recovery halos. Landing markers avoid duplicate emissions for fatal response knockdowns.
- Existing v18 Guard/Disrupt anchors and effects remain. The shared battle.gd/Fighter/rules and every original/source art file are untouched. Save schema is unchanged; only release metadata advances to 19.0.0-test1.

## Constraints to preserve

Failed hero / interrupted-monster retreat is actual world displacement with 2x distance; stand and walk from the landing, never tween back. Side-step remains the prior temporary retreat/return and must preserve another hero's already-paid cast. UI responses stay on the right. Keep warnings/NOW/success prompts, damage, cooldowns, charges, Perfect windows, targeting and enemy cycles.

2D FX never modify combat coordinates. Healing follows current recipient feet; miss/landing stays at its captured world point. Pause and x2 come from `_step`. Reduce Motion removes ghosts and moving dust/debris, holds healing lights still, and preserves essential gameplay movement. Do not replace it with independent Tween/particle wall clocks.

## Evidence

316 assertions across six selected suites PASS. 2,796 eligible wave-travel samples, zero frozen. Eight final OpenGL Compatibility PNG stills. Full Auto/manual/idle outcomes match v18. See VALIDATION.md, docs/qa/v19 and previews/v19. Four unrelated campaign/asset-motion suites were not rerun; do not describe prior results as this release's checks. Phone/tablet performance and exports remain unmeasured.

Re-run the targeted command in README.md. Only implement additional v16/v20 or polish scope when the user selects it.
