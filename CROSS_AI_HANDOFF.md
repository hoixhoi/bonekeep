# BONEKEEP v22.0.0-test1 handoff

Branch `v22` enhances Stage 1 Fenfang's wolf sprite and surrounding VFX using the user's three-panel reference. The baseline is the complete imported v20 project; the original handoff and validation are preserved under `docs/history`.

## Implementation

- `assets/characters/bosses/fenfang.png`: twenty original generated body frames, four each for idle/walk/attack/howl/defeat. Ordinary wolves and all other actor art remain unchanged.
- `assets/vfx/fenfang_enrage.png`: four generated crimson flame-corona frames, rendered behind the body with external lightning/cracks.
- `assets/catalog.json` is still the canonical mapping. `sequence` actors add explicit animation arrays; `scripts/fighter.gd` samples them without changing release, state or damage timing. `scripts/vfx_assets.gd` is generated alongside the existing three runtime asset files.
- `scripts/fenfang_effects.gd` contains bounded render-only warning runes/sweeps, actual Perfect Guard gold impact and enrage effects. No new combat clock, RNG, permanent particle system or viewport.
- `scripts/reaction_battle.gd` assigns only the Stage 1 Boss's skin, draws two effect passes and samples the enrage howl from the existing presentation shot. Reduced Motion keeps static cues and skips moving flames/rays/embers.
- Knockdown bounds for the new skin use the original wolf's logical envelope, preserving exact retreat/landing positions even near screen edges. Art bounds must never feed new positioning into combat.

Source grids, manual prompts, shared scale profile, transparent frames, strict QC metadata and SHA-256 provenance live in `art_source/fenfang`. The reviewed frames rebuild through `tools/assemble_fenfang_assets.py`, then `tools/build_assets.py`. The original rejected edge-contact howl/aura sheets are retained as history; the originals in `/workspace/generated_images` also remain in place but are not required by the repository.

## Verify and preserve

Use default Godot **4.7.2.stable.official.ed1daf0bf**, Compatibility renderer. `tools/run_checks.py` now includes `fenfang_sprite_v22_check`; existing numeric legacy animation checks still cover the original 25 actors separately. Executed results are in `docs/qa/v22` and `VALIDATION.md`. Twelve real desktop OpenGL PNG captures plus a three-state comparison are under `previews/v22`; captures verify logical camera/unit-position restoration. No gameplay video was requested or made.

Keep original Boss cycles, HP/damage/cooldowns, enrage threshold, response timing, right-side response controls, automatic targeting, ×2/pause, doubled retreat and rise/walk from actual landing position. Preserve save schema and v20 presentation holds. This Git branch update advances release metadata but does not rewrite the original v20 ZIP manifest.

Phone/tablet performance and mobile/Web exports remain unmeasured. Do not describe software-rendered captures as device performance validation.
