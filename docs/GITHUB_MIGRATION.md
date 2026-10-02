# GitHub migration — v20.0.0-test1

## Proposed destination

- Account: `hoixhoi`
- Repository: `bonekeep`
- Visibility: private
- Default branch: `main`

## Import contents

The import preserves all **413 files** from the delivered
`BONEKEEP_Boss_Presentation_Godot_4.7.2_v20.0.0-test1.zip`, byte for byte.
Its SHA-256 is
`4f4e33f0409e4e096b247913a3fde73ea1500292b52e6cfd9e0ca16b69899e27`.

The repository root contains `project.godot`; no enclosing `bonekeep` folder is
needed inside the repository. Game code, runtime art, original/retired art,
asset tooling, historical checks and static previews are all retained.

Git-only additions are `.gitignore`, `.gitattributes`, `AGENTS.md`, and this
migration note. They do not change game behavior. The delivered package manifest
continues to describe its original release files.

Generated editor caches, local saves, recording harnesses, gameplay videos,
ZIP archives, and the downloaded Godot runtime are outside this import.

## Development

1. Clone the repository.
2. Install Godot 4.7.2.
3. Import root `project.godot` and run with F5.
4. Read `AGENTS.md` before editing. Python asset/check tooling requires Pillow.

For Codex cloud work, grant the GitHub app access to this private repository,
then select it when creating a Codex environment/task. Graphical captures need
a display; headless code/asset checks are listed in `AGENTS.md`.

## Migration verification

Every release file is compared with the ZIP source before committing. The
initial commit tracks all 413 release files plus the four Git-only additions.
No gameplay changes are introduced by this migration.
