# Small Heroes · Skill previews

[View the four scenes](../../previews/v29/skill_showcase.png)

The 20-second reel uses the campaign controller, full portrait HUD and the
current hero sprites. A separate battle subclass adds the effects for review.
Normal battles and practice routes never instantiate it.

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

Use Godot 4.7.2 with the Compatibility renderer, a graphical display, Python 3
and FFmpeg with libx264 and AAC. Import the project once before the first
capture. From the project root on Linux, run

```sh
python3 tools/skill_showcase/render.py
```

The script uses temporary XDG directories and records 600 frames plus
positional stereo audio with Godot Movie Maker. Allow about 1.2 GB of temporary
space. It compensates for the measured 40 ms mixer delay at 30 fps and writes
`recordings/v29-skill-showcase.mp4` with four chapters, 864 × 1536 video
and 48 kHz stereo sound. Recordings stay outside Git.

The checked-in mono cues are ready to play. To regenerate them, run
`python3 tools/skill_showcase/synth.py` with NumPy and SciPy. The generator
uses seeded noise, oscillators, plucked harmonics and impulse responses.
Godot places each voice in the listener's 3D scene and adds quieter reflections
from the opposite side. The two transparent battle viewports carry the meshes
behind and in front of the sprites.

## Check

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
