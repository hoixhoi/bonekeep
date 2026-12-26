"""Compare all 40 battle skills, capture keyframes or record a chaptered review.

    python3 tools/skill_showcase/roster.py --check
    python3 tools/skill_showcase/roster.py --stills /tmp/stills --ids 0,4,23
    python3 tools/skill_showcase/roster.py --work /tmp/capture
    python3 tools/skill_showcase/roster.py --work /tmp/capture --encode-only

Use a graphical display for stills and movies. Movie processing requires FFmpeg,
FFprobe, NumPy and SciPy. Each command runs in an isolated save profile.
"""
import argparse
import json
import os
from pathlib import Path
import re
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[2]
FPS = 24
FRAMES = 54
RATE = 48000
STEP = RATE // FPS


def capture(args, work):
    with tempfile.TemporaryDirectory(prefix="roster-profile-") as profile:
        env = os.environ.copy()
        for kind in ("DATA", "CONFIG", "CACHE"):
            path = Path(profile) / kind.lower()
            path.mkdir()
            env[f"XDG_{kind}_HOME"] = str(path)
        command = [args.godot, "--path", str(ROOT)]
        if args.check:
            command.extend(["--headless", "--audio-driver", "Dummy"])
        else:
            command.extend(["--rendering-method", "gl_compatibility", "--single-window",
                            "--resolution", "540x960", "--fixed-fps", str(FPS)])
            if args.stills:
                command.extend(["--audio-driver", "Dummy"])
            else:
                command.extend(["--write-movie", str(work / "reel.avi")])
        command.extend(["--script", "res://tools/skill_showcase/roster.gd", "--"])
        if args.check:
            command.append("--check")
        if args.stills:
            command.append(f"--stills={args.stills.resolve()}")
        if args.ids:
            command.append(f"--ids={args.ids}")
        log = work / ("check.log" if args.check else "stills.log" if args.stills else "render.log")
        with log.open("w") as stream:
            result = subprocess.run(command, env=env, stdout=stream, stderr=subprocess.STDOUT)
        report = log.read_text()
        print(report)
        result.check_returncode()
        expected = "ROSTER_CHECK PASS" if args.check else "ROSTER PASS"
        if "ERROR:" in report or expected not in report:
            raise RuntimeError("Incomplete game capture")
        if args.stills:
            for skill in map(int, re.findall(r"^CHAPTER \d+ (\d+) ", report, re.M)):
                if not (args.stills / f"{skill:02}.png").is_file():
                    raise RuntimeError(f"No still for skill {skill}")


def probe(path):
    return json.loads(subprocess.check_output([
        "ffprobe", "-v", "error", "-show_streams", "-show_chapters", "-of", "json", path]))


def stereo(path):
    import numpy as np

    pcm = subprocess.check_output(["ffmpeg", "-v", "error", "-xerror", "-i", path,
                                   "-vn", "-ar", str(RATE), "-f", "f32le", "-"])
    return np.frombuffer(pcm, dtype="<f4").reshape(-1, 2)


def offsets(data, cues):
    """Match the first cue of every take to its frame on the combat clock."""
    import numpy as np
    from scipy.io import wavfile
    from scipy.signal import correlate

    delays = []
    for frame, name in cues:
        rate, sample = wavfile.read(ROOT / "assets" / "skill_audio" / (name + ".wav"))
        assert rate == RATE
        cue = sample[:STEP * 2].astype(float)
        window = data[(frame - 2) * STEP:(frame + 6) * STEP].sum(axis=1, dtype=float)
        # Normalize each window before selecting the peak. A raw dot product
        # favors louder harmonics later in swells such as Holy Light.
        cue -= cue.mean()
        n = len(cue)
        sums = np.r_[0, np.cumsum(window)]
        energy = np.r_[0, np.cumsum(window**2)]
        variance = energy[n:] - energy[:-n] - (sums[n:] - sums[:-n])**2 / n
        norm = np.sqrt((cue @ cue) * np.maximum(variance, 1e-8))
        scores = correlate(window, cue, mode="valid") / norm
        start = int(np.argmax(scores))
        score = scores[start]
        if not score > 0.5:
            raise RuntimeError(f"Missing onset for {name} at frame {frame}, correlation {score:.2f}")
        delays.append(start - 2 * STEP)
    return np.array(delays)


def encode(work, output):
    import numpy as np

    movie = work / "reel.avi"
    report = (work / "render.log").read_text()
    chapters = re.findall(r"^CHAPTER (\d+) (\d+) (.+)$", report, re.M)
    frames = len(chapters) * FRAMES
    if not frames or f"ROSTER PASS frames={frames}" not in report.splitlines() or "ERROR:" in report:
        raise RuntimeError("Incomplete or failed Godot render")
    events = [(int(tick), name) for tick, name in re.findall(r"^CUE (\d+) (\w+)", report, re.M)]
    metadata = work / "chapters.txt"
    cues = []
    with metadata.open("w") as stream:
        print(";FFMETADATA1", "title=Small Heroes · Skills", sep="\n", file=stream)
        for i, (start, skill, title) in enumerate(chapters):
            tick = i * FRAMES
            assert int(start) == tick
            cues.append(next(event for event in events if tick <= event[0] < tick + FRAMES))
            print("[CHAPTER]", f"TIMEBASE=1/{FPS}", f"START={tick}", f"END={tick+FRAMES}",
                  f"title={title}", sep="\n", file=stream)
            print(f"{tick / FPS:6.2f}s   {int(skill):02}   {title}")
    video, audio = probe(movie)["streams"][:2]
    print(f"Godot capture {video['width']}x{video['height']} at {video['avg_frame_rate']} fps")
    assert video["width"] * 16 == video["height"] * 9 and audio["channels"] == 2
    # Measure the actual mixer delay instead of assuming a device-specific buffer.
    source = stereo(movie)
    delay = int(np.median(offsets(source, cues)))
    print(f"Mixer delay {1000 * delay / RATE:.1f} ms")
    mix = np.zeros((frames * STEP, 2), dtype="<f4")
    length = min(len(mix) + min(delay, 0), len(source) - max(delay, 0))
    mix[max(-delay, 0):max(-delay, 0)+length] = source[max(delay, 0):max(delay, 0)+length]
    # A quiet edge at the cut prevents clicks from longer reverb tails.
    takes = mix.reshape(len(chapters), FRAMES * STEP, 2)
    takes[:, -4800:] *= np.linspace(1, 0, 4800)[None, :, None]
    mix *= min(1.0, 0.86 / np.max(np.abs(mix)))
    sound = work / "stereo.f32"
    mix.tofile(sound)
    output.parent.mkdir(parents=True, exist_ok=True)
    subprocess.run([
        "ffmpeg", "-v", "error", "-xerror", "-y", "-i", movie,
        "-f", "f32le", "-ar", str(RATE), "-ac", "2", "-i", sound, "-i", metadata,
        "-map", "0:v:0", "-map", "1:a:0", "-map_metadata", "2", "-map_chapters", "2",
        "-t", str(frames / FPS), "-c:v", "libx264", "-preset", "fast", "-crf", "15",
        "-vf", "scale=540:960:out_color_matrix=bt709,format=yuv420p",
        "-colorspace", "bt709", "-color_primaries", "bt709", "-color_trc", "bt709",
        "-c:a", "aac", "-b:a", "224k", "-movflags", "+faststart", output], check=True)
    info = probe(output)
    video, audio = info["streams"][:2]
    assert (video["width"], video["height"], video["avg_frame_rate"]) == (540, 960, f"{FPS}/1")
    assert int(video["nb_frames"]) == frames and len(info["chapters"]) == len(chapters)
    assert audio["channels"] == 2 and int(audio["sample_rate"]) == RATE
    assert abs(float(audio["duration"]) - frames / FPS) < 0.002
    decoded = stereo(output)
    assert np.max(np.abs(decoded)) < 1.0
    errors = np.abs(offsets(decoded, cues))
    for i, chapter in enumerate(info["chapters"]):
        assert chapter["tags"]["title"] == chapters[i][2]
        assert abs(float(chapter["start_time"]) - i * FRAMES / FPS) < 0.001
        take = decoded[i * FRAMES * STEP:(i+1) * FRAMES * STEP]
        assert np.std(take[:, 0] - take[:, 1]) > 0.0001, f"Mono chapter {i + 1}"
    assert errors.max() < STEP, f"Sound onset error {errors.max()} samples"
    print(f"PASS • {len(chapters)} chapters • worst first-cue drift {errors.max() / RATE * 1000:.1f} ms")
    print(output)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    modes = parser.add_mutually_exclusive_group()
    modes.add_argument("--check", action="store_true")
    modes.add_argument("--stills", type=Path)
    modes.add_argument("--encode-only", action="store_true")
    parser.add_argument("--ids", help="Comma-separated logical skill IDs, 0 through 39")
    parser.add_argument("--godot", default="godot")
    parser.add_argument("--work", type=Path, help="Keep raw render and timing log in this directory")
    parser.add_argument("--output", type=Path, default=ROOT / "recordings/v29-skills.mp4")
    args = parser.parse_args()
    if args.encode_only and not args.work:
        parser.error("--encode-only requires --work")
    with tempfile.TemporaryDirectory(prefix="small-heroes-skills-") as folder:
        work = (args.work or Path(folder)).resolve()
        work.mkdir(parents=True, exist_ok=True)
        if not args.encode_only:
            capture(args, work)
        if not args.check and not args.stills:
            encode(work, args.output)
