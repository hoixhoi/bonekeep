# Fenfang sprite and VFX — v22.0.0-test1

The supplied three-panel boss concept defines the visual direction: a heavy charcoal-gray wolf with a spiked mane, red-orange eyes, clear ivory fangs, a red warning circle, gold shield impact and crimson enrage energy. Only Stage 1 Fenfang receives the new body skin. The reference's HUD is a visual context; this change retains the existing game UI and controls.

## Artwork and playback

`assets/characters/bosses/fenfang.png` contains twenty authored body frames: four each for idle, walking, attack, howl and defeat. Raw images were generated through the built-in image generator as separate action grids; the `generate2dsprite` processor performs chroma cleanup, component selection, shared-scale processing and feet alignment. The idle establishes one reusable processing profile for all body actions. Rejected edge-touching howl/aura generations remain with the source history; accepted sheets pass strict containment QC.

`art_source/fenfang` retains prompts, original generated sheets, transparent sheets, individual frames, QC metadata and source hashes. `tools/assemble_fenfang_assets.py` assembles already-reviewed images without generating or redrawing artwork and updates the canonical catalog. Run `python3 tools/assemble_fenfang_assets.py`, then `python3 tools/build_assets.py` to rebuild runtime data from those preserved processed frames.

The new `sequence` catalog layout permits variable frame counts and explicit animation lists. Legacy 10/16-frame actors keep their existing playback. Fenfang idles at six frames per second and walks at the existing 8.5 frame cadence. Attack and howl sequences place the impact frame at the original release event; render sampling never emits damage or mutates combat. Defeat settles into a final closed-eye resting pose. Shared scale and foot anchors preserve natural crouching without resizing each pose.

## Effects

- Live windups display red/orange elliptical runes and curved warning sweeps; their brightness samples the actual countdown and disappears on release.
- An actual Perfect Guard creates a gold hex shield, contact rays and ground debris. Pressing Guard alone does not trigger the Perfect effect. Retained impact events are capped at two and expire after 0.58 simulation seconds.
- Enraged Fenfang has a four-frame generated crimson flame corona, angular lightning and glowing ground cracks. Its aura is layered behind the body to keep the face readable.

All effects use the existing clocks and camera restoration. Pause and Perfect hitstop freeze effects with combat; ×2 follows existing simulation playback. Reduce Motion holds idle, removes animated flame/ray/ember decoration and preserves quiet static warning, shield and ground cues. No audio, extra particles, subviewports or new permanent effect timers are introduced.

## Preserved behavior and validation

Boss AI remains `wolf` while its visual skin is `fenfang`. HP, damage, speed, reach, cooldowns, charges, fixed move cycle, enrage threshold, rewards, targeting, skill ordering, retreat distances and save format retain the baseline behavior. Existing stages and ordinary wolf encounters retain their original artwork.

Knockdown boundary calculations retain the original wolf envelope because those bounds feed back into actual combat positions. A right-edge Disrupt regression compares old/new skins through retreat and landing so wider new art cannot change positioning or targeting. Natural Auto and manual Stage 1 comparisons also retain identical frame-by-frame Boss positions, damage, responses, duration and results.

`tools/fenfang_sprite_v22_check.gd` checks atlas bounds/content, every sequence frame, release synchronization, legacy wolf isolation, actual Perfect/ordinary Guard behavior, effect lifetimes and pause/hitstop/reset behavior. Existing animation and combat suites provide regression coverage. Real Compatibility renderer captures verify that drawing restores the logical camera and unit positions. See `VALIDATION.md` and `docs/qa/v22` for executed results; no mobile/Web export or hardware performance claim is made. `MANIFEST.json` continues to describe the original delivered v20 package because this is a Git branch update, not a new ZIP package.
