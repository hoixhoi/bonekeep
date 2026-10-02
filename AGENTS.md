# BONEKEEP development guide

## Baseline and scope

The initial import is the delivered Godot **v20.0.0-test1** project. Read
`README.md`, `CROSS_AI_HANDOFF.md`, and `docs/reaction_trial_v20.md` before
changing combat or presentation. Use Godot **4.7.2** with the Compatibility
renderer. Open the root `project.godot` and run with F5.

Do only the changes requested in the current task. Keep the existing art and
asset layout unless asset changes are requested. Keep response skills on the
right, automatic targeting, visible warnings/success feedback, doubled retreat
distance, and standing/walking forward from the actual landing point. Preserve
combat values, fixed Boss cycles, enrage behavior, and the existing save schema
unless changes to these are requested.

## Source and assets

Track `scripts/`, `scenes/`, `assets/`, `art_source/`, `docs/`, `previews/`, and
`tools/`. Keep Godot `.uid` files. Never commit generated `.godot/` caches, local
player saves, builds, credentials, ZIP deliverables, or gameplay recordings.
Original/retired art and historical QA are intentional parts of this project.

`assets/catalog.json` owns the asset mapping. Generated files include
`scripts/animation_data.gd`, `scripts/ui_assets.gd`, and
`scripts/environment_assets.gd`. Install Pillow and use
`python3 tools/build_assets.py --check` to validate their consistency. Read the
asset documentation before rebuilding; preserve source-image hashes and crops.

## Checks

Use the relevant checks for the requested change. Full v20 checks are documented
in `VALIDATION.md` and may be run with:

```sh
python3 tools/run_checks.py --godot /absolute/path/to/godot --suite boss_presentation_v20_check --suite response_effects_v19_check --suite reaction_presentation_check --suite reaction_animation_check --suite reaction_ui_check --suite reaction_check --suite travel_response_check
python3 tools/build_assets.py --check
```

These checks use isolated temporary saves. PNG capture tools need a graphical
display. Report what was actually run; do not claim unperformed mobile or Web
validation. Record or upload gameplay video only when requested.

Update version and documentation when making a new release. `MANIFEST.json`
describes the delivered v20 package, not later Git-only documentation additions;
regenerate package metadata with the project packaging tool for future ZIPs.
