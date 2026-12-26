# Small Heroes · Skill effects and spatial sound

[View the full roster](../../previews/v29/skill_roster.jpg)

Campaign and both practice routes use `scripts/skill_reaction_battle.gd`.
This subclass observes accepted responses, actual releases, recipients and
projectile impacts from `reaction_battle.gd`. The capture tools add a title
and stage the encounter. All game effects use the same runtime.

## Review all 40 skills

Import the project in Godot 4.7.2 first. Use the Compatibility renderer and a
graphical display for stills or movies. Python 3, NumPy, SciPy, FFprobe and
FFmpeg with libx264 and AAC are required for movie encoding and verification.
From the project root on Linux, run

```sh
python3 tools/skill_showcase/roster.py --check
python3 tools/skill_showcase/roster.py --stills /tmp/skill-stills
python3 tools/skill_showcase/roster.py
```

The last command writes `recordings/v29-skills.mp4`, a 90-second review at
540 × 960, 24 fps with 48 kHz stereo. The encoder measures mixer delay and
checks the decoded chapter names, frame count, sound onset, peak and channel
separation. Each of the 40 chapters runs for 2.25 seconds. The review uses
logical skill order. Recover and Sidestep stay on the right in the battle HUD.

Use `--ids 0,4,23` to select individual skills. Set `--work /tmp/skill-reel` to
keep the raw capture and timing log. Add `--encode-only` to re-encode that
capture. All runs use temporary save directories. Keep recordings outside Git.

| Start | Heroes |
| --- | --- |
| 0 s | Warrior, Wizard, Cleric, Ranger |
| 18 s | Paladin, Rogue, Druid, Gunner |
| 36 s | Samurai, Frost Mage, Priest, Beast Tamer |
| 54 s | Valkyrie, Monk, Alchemist, Sniper |
| 72 s | Dragoon, Rune Witch, Bard, Trapper |

The headless check compares 8,640 simulation steps with the original combat
controller across both speeds and motion settings. It also checks cue order,
mesh creation and cleanup, pause, actual responses and revivals.

## Runtime

The skill meshes in `scripts/skill_fx/` share the two existing transparent
3D layers with defensive responses and wolf effects. The combat clock drives
flight, contact, protection windows and particle decay. **Reduce motion**
retains the original compact cues and skips the additional mesh batches.
**Skill sounds** controls audio independently. Existing saves default to sound
on. The save schema remains 4.

The 55 original v29 mono samples in `assets/skill_audio/` include eight projectile launch
sounds and the five approved skills’ original cues. The game positions voices
in 3D relative to the battlefield, adds quieter reflections and limits the
combined effects on a dedicated bus. Regenerate the samples with
`python3 tools/skill_showcase/synth.py` using NumPy and SciPy. This script
leaves the eight Sound-generated v30 samples for skills 40–47 untouched.

## Original four-skill showcase

[View the four scenes](../../previews/v29/skill_showcase.png)

| Start | Skill | What to watch and listen for |
| --- | --- | --- |
| 0 s | Wizard · Fireball | The stereo sweep follows the molten orb. The explosion starts on contact. |
| 5 s | Dragoon · Sky Vault | A rising whistle follows the leap. Ice crystals and a low impact mark the landing. |
| 10 s | Bard · Healing Hymn | A harp phrase leads into a chime at each ally. The fallen Dragoon rises inside the seal. |
| 15 s | Sniper · Suppress Fire | A short burst interrupts the enemy. The violet fragments and glassy echo mark a successful break. |

## Warrior · Power Slash

[View the Power Slash impact](../../previews/v29/power_slash.png)

The standalone five-second take uses the starter party on Moonlit Bridge.
The blade charges at 1.20 s. At 1.50 s the crescent crosses the first enemy
and a smaller flash marks the second. Listen for the rising sweep, a low
impact and a higher metallic echo to the right. Damage and target selection
come from the battle controller. Reduce Motion keeps the original 2D cleave.

Render and verify just this take with the tools described below.

```sh
python3 tools/skill_showcase/render.py --skill power-slash
python3 tools/skill_showcase/verify.py --skill power-slash
```

The output is `recordings/v29-power-slash.mp4`. The verifier decodes 150
frames, checks the stereo movement and compares all three sounds with
their expected combat frames.

## Render the four-skill reel

```sh
python3 tools/skill_showcase/render.py
```

The script uses temporary XDG directories and records 600 frames plus
positional stereo audio with Godot Movie Maker. Allow about 1.2 GB of temporary
space. It compensates for the measured 40 ms mixer delay at 30 fps and writes
`recordings/v29-skill-showcase.mp4` with four chapters, 864 × 1536 video
and 48 kHz stereo sound. Recordings stay outside Git.

## Check the original takes

Run `python3 tools/skill_showcase/verify.py` after encoding. This uses FFprobe,
FFmpeg, NumPy and SciPy to check the chapters, decode all 600 frames, check
stereo movement and compare each of the nine original sounds with the mix.
Each onset must fall within one frame of its expected battle event.

The opening positions, movement speeds, initial health and input times are
staged for clarity. The game determines who gets hit, healed, revived or
interrupted. The check compares these encounters against the regular controller
at both speeds and motion settings. It also exercises pause, cancellation,
rejected inputs, overlapping casts, a late response, Power Slash retargeting
and the splash damage boundary.

```sh
profile=$(mktemp -d)
XDG_DATA_HOME="$profile/data" XDG_CONFIG_HOME="$profile/config" XDG_CACHE_HOME="$profile/cache" \
  godot --headless --audio-driver Dummy --script res://tools/skill_showcase/check.gd
```

For a graphical review of the original cues with Reduce Motion enabled, use
the same isolated profile and run

```sh
XDG_DATA_HOME="$profile/data" XDG_CONFIG_HOME="$profile/config" XDG_CACHE_HOME="$profile/cache" \
  godot --resolution 432x768 --fixed-fps 30 --audio-driver Dummy \
  --script res://tools/skill_showcase/record.gd -- --reduced --stills="$profile/stills"
```

Append `--skill=power-slash` to the Godot command for the standalone take.
