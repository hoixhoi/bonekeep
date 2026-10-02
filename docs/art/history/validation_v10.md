# v10.0.0-test1 validation

v10 changes the first-stage warning and response feedback UI. The project was based on the verified complete v9 archive. All 53 PNG assets are byte-identical to v9; combat rule data, base battle code, artwork and animation are unchanged.

Godot 4.7.2 imported the project and ran these automated suites:

- Reaction UI: 35 assertions passed.
- Reaction combat: 32 assertions passed.
- Campaign / progression: 44 assertions passed, including stages 1–6.
- Existing movement / combat: 45 assertions passed.
- Crystal expansion: 67 assertions passed, including stages 7–12.
- Total: 223 assertions.

UI checks cover preparation and effective response windows, recommended skills, active responses, empty charges, dead enemies, real success events, partial and perfect blocks, interruption, evasion, recovery, revival, failed and wrong responses, simultaneous warnings and success feedback, reset, pause and x2 timing. Success is emitted on the actual effect, not on the input press. Its display lasts 1.3 real seconds at either speed.

Full first-stage simulation results remained the same as v9:

| Controller | Result | Duration | Remaining party HP |
|---|---|---|---|
| Timed manual response script, no offensive skills | Won | 117.1 s | 1364 / 1418 |
| Auto | Won | 90.4 s | Not used as a balance target |
| No skill input | Lost | 107.25 s | 0 |

This is automated input, not a human playtest. Existing checks also cover charge consumption/regeneration, MP independence, healing and revival priority, ignored arena targeting taps, original party selection, fixed baseline stats, saved roster preservation, stage routing, victory, rewards and save persistence.

Nine in-engine still screenshots were rendered with Godot's OpenGL compatibility renderer on an authenticated local virtual display and visually inspected: briefing, preparation warning, NOW warning and button highlight, perfect Guard success, caster warning, boss warning, recovery cue, healing success, and simultaneous warning with success. Text remained within the panels; the compact simultaneous layout leaves the hero health bars, boss bar and skill controls visible. The screenshots are review intermediates; the included capture utility can reproduce them. No gameplay video was made.

Before delivery, the source ZIP is checked for a valid central directory, duplicate or missing entries, CRC errors, and byte counts / SHA-256 hashes for every manifest-listed file. Generated Godot caches and texture import sidecars are omitted; Godot regenerates them from the complete sources on first import.

Human reaction timing, physical touch controls, audio and mobile exports have not been tested in this environment.
