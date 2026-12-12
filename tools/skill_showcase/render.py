"""Record the four in-engine takes, then deliver one chaptered stereo MP4."""
import argparse
from pathlib import Path
import os
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[2]
TAKES = ("Fireball", "Sky Vault", "Healing Hymn", "Suppress Fire")
FPS = 30
SECONDS = 5 * len(TAKES)


def capture(work, godot):
    # The showcase never needs the player's actual preferences or saves.
    profile = os.environ.copy()
    for kind in ("DATA", "CONFIG", "CACHE"):
        folder = work / kind.lower()
        folder.mkdir(exist_ok=True)
        profile[f"XDG_{kind}_HOME"] = str(folder)
    script = "res://tools/skill_showcase/record.gd"
    command = [
        godot, "--path", str(ROOT), "--rendering-method", "gl_compatibility",
        "--single-window", "--resolution", "864x1536", "--fixed-fps", str(FPS),
        "--write-movie", str(work / "reel.png"), "--script", script,
    ]
    log = work / "render.log"
    with log.open("w") as output:
        result = subprocess.run(command, env=profile, stdout=output, stderr=subprocess.STDOUT)
    print(log.read_text())
    result.check_returncode()


def encode(work, output):
    log = (work / "render.log").read_text()
    if "SHOWCASE PASS frames=600" not in log or "ERROR:" in log:
        raise RuntimeError("Incomplete or failed Godot capture")
    if not all((work / f"reel{i:08}.png").exists() for i in range(SECONDS * FPS)):
        raise RuntimeError("Missing Movie Maker frames")
    metadata = work / "chapters.txt"
    with metadata.open("w") as file:
        print(";FFMETADATA1", "title=Small Heroes • Skill Showcase", sep="\n", file=file)
        for i, title in enumerate(TAKES):
            print("[CHAPTER]", "TIMEBASE=1/1000", f"START={i * 5000}",
                  f"END={(i + 1) * 5000}", f"title={title}", sep="\n", file=file)
    # Godot 4.7.2 queues positional voices for the next physics and mixer updates.
    # Measured against the source transients at 30 fps, 48 kHz. Preserve every
    # visual frame, compensate the mixer once, then pad the quiet final fade.
    mix = f"atrim=start=0.040,asetpts=PTS-STARTPTS,apad=whole_dur={SECONDS}"
    output.parent.mkdir(parents=True, exist_ok=True)
    subprocess.run([
        "ffmpeg", "-hide_banner", "-loglevel", "error", "-y",
        "-framerate", str(FPS), "-i", str(work / "reel%08d.png"),
        "-i", str(work / "reel.wav"), "-i", str(metadata),
        "-map", "0:v", "-map", "1:a", "-map_metadata", "2", "-map_chapters", "2",
        "-t", str(SECONDS), "-c:v", "libx264", "-preset", "fast", "-crf", "14",
        "-vf", "scale=out_color_matrix=bt709,format=yuv420p",
        "-colorspace", "bt709", "-color_primaries", "bt709", "-color_trc", "bt709",
        "-af", mix, "-c:a", "aac", "-b:a", "224k", "-ar", "48000", "-ac", "2",
        "-movflags", "+faststart", str(output),
    ], check=True)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--godot", default="godot")
    parser.add_argument("--output", type=Path, default=ROOT / "recordings/v29-skill-showcase.mp4")
    args = parser.parse_args()
    with tempfile.TemporaryDirectory(prefix="small-heroes-") as directory:
        capture(Path(directory), args.godot)
        encode(Path(directory), args.output)
    print(args.output)
