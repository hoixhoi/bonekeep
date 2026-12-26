# BONEKEEP v30.0.0 handoff

The `v30` branch appends Sunken Reach to the complete campaign and incorporates
remote v29 (`944c7b9`). Preserve the v29 roster menus, repaired animation assets,
portrait framing, reaction HUD, and the existing forty skills' cinematic effects
and spatial audio. Earlier history and the v27 correction remain documented in
`CHANGELOG.md` and `docs/v27_v26_integration.md`.

## Runtime and IDs

`scripts/sunken_reach_data.gd` appends hero IDs **20–23**, skill IDs **40–47**,
stage IDs **30–35**, and ordinary enemy IDs **26–30**. Displayed chapters are
31–36. The campaign contains 24 heroes, 48 skill slots and 36 stage results.
Existing IDs, earlier combat values, Boss cycles, 40% enrage, automatic
targeting, warning/success feedback, doubled retreat and movement from actual
landing positions remain authoritative.

Corsair, Tidecaller, Pearlkeeper and Harpooner use response roles **3, 1, 2, 0**.
These map Slipstream to Sidestep, Undertow to Disrupt, Lifeline to Recover and
Reef Guard to Guard.
Their ordinary left skills use MP and cooldowns. Their right responses use charges.
Frostfall heroes 16–19 retain response role `-1` and both original MP skills.
Do not infer response behavior from a broad `hero_index >= 16` test. The newer
sea heroes have charge responses. Mixed parties must resolve roles by identity.

Ordinary Sunken skills release through the existing action and projectile events.
Broadside hits a primary target and nearby foes, Riptide roots on impact, Pearl
Mend heals living allies, and Anchor Shot roots its target. Lifeline revives
a fallen ally at their landing position and grants a pearl shield.
Sunken Boss payloads live in `_sunken_boss_special`, with the shared reaction
controller capturing protection at release for projectile flight.

Camp's TRY SUNKEN REACH starts stage index 30 with the four sea heroes at fixed
base stats. Practice follows the complete route and Boss fight, grants no rewards,
and leaves saved party, wallet, upgrades, preferences, stars and save bytes intact.
Frostfall practice at stage index 27 and the original Stage 1 trial remain
reachable. The v29 single-roster Heroes view, role filters, sort modes, detail
panels and equipped-slot party picker expose the expanded roster.

## Saves

Schema remains **4**. The application name remains
`Small Heroes - Crystal Caverns` to retain the user directory. Current v27.2/v29
saves preserve all twenty ranks, forty skill ranks and thirty stage results,
then append four, eight and six zero entries respectively. Preserve all options,
including `skill_sound`, and retain selected-party IDs. The optional `music` and
`effects` keys inherit `skill_sound` on older saves, then persist independently.

Only schema-4 saves with exact release `27.0.0` or `27.1.0` use the published-v27
migration. Winter hero/rank IDs 8–11 move to 16–19, skill/rank IDs 16–23 move to
32–39, and stage results 12–17 move to 24–29. Earlier original-region entries,
wallet and preferences remain intact. This migration cannot reconstruct values
already overwritten or truncated by those earlier releases. v30 does not add
another relocation or change the save directory.

## Assets and presentation

`assets/catalog.json` is authoritative. Generate `animation_data.gd`,
`ui_assets.gd` and `environment_assets.gd` through `tools/build_assets.py`.
Do not hand-edit generated maps or replace earlier source-image hashes.

The 54 existing actors retain v29's repaired `actions18` assets and chibi
presentation. New assets under `art_source/sunken_reach/` include preserved hero,
monster, scenery and skill atlases with SHA-256 records in `sources.json`.
`tools/build_sunken_reach_assets.py` registers ten `actions5` actors, reviewed
integer frame windows and foot pivots, four portraits, eight icons, six scenery
crops and their six matching roads. Each new actor has five source poses.
Other actions reuse the closest pose. See the source README and
`docs/art/animation_repairs.md` for the two asset contracts.

Sunken scenery routing starts at stage index 30, ahead of the Frostfall branch.
The backdrop preserves its aspect ratio with bounded drift. Matching roads scroll
independently. Decorative bubbles use the combat clock and freeze under Reduce
Motion. Retain existing winter movement, snowfall, Sky Vault's arc, v29 skill
presentation and sound preferences.

The menu owns one `scripts/game_audio.gd` node. It crossfades the loops in
`assets/audio/music/` and handles non-spatial effects in `assets/audio/effects/`.
Managed battle scenes signal boss arrivals, pause changes and combat cues.
The separate 3D player in `scripts/skill_fx/sound.gd` handles all 48 skills.
Keep the eight Sound-generated `skill_40.wav` through `skill_47.wav` files
alongside the 55 v29 samples. The v29 synthesizer only rebuilds the older set.
The master limiter in `default_bus_layout.tres` protects the combined signal.

## Verification and delivery

Run `tools/build_assets.py --check` and `tools/run_checks.py` with output
`docs/qa/v30`. Keep the earlier regression suites. The new
`sunken_reach_v30_check` covers legacy save retention, new IDs, actual casts,
responses, touch navigation, mixed parties, practice isolation, complete
campaign routes and duplicate-reward prevention.
The `audio_v30_check` suite captures the stereo mix through Godot's Dummy
driver. Tests that destroy a playing menu should await `audio_test.gd`'s
`drain` helper before exiting so the mixer can release its buffers.

`tools/capture_sunken_reach_v30.gd` writes native Compatibility stills under
`previews/v30`, using a graphical display and isolated XDG profiles. Review menus,
new actors, all six stages, the final Boss, pause/Reduce Motion and scroll seams.
Use `VALIDATION.md` for test results. Do not infer mobile/Web exports,
hardware FPS or endurance from desktop simulation and software-rendered stills.

Keep earlier QA and previews as historical evidence. Track `.uid` files.
Exclude generated caches, player saves, builds, ZIPs and gameplay recordings.
`MANIFEST.json` remains the original v20 inventory. No recording is required by
this release's capture script.
