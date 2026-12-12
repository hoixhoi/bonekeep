"""Check an encoded movie against its chapters and original sound cues."""
import argparse
import json
from pathlib import Path
import subprocess

import numpy as np
from scipy.io import wavfile
from scipy.signal import butter, correlate, sosfilt

from render import FPS, SKILLS, TAKE_SECONDS, chapters, default_output

# First onset of each source, in output frames. The first chime plays at unity
# pitch. Subsequent harmony notes use the same sample at different pitches.
CUES = {
    None: {30: ["fire_charge"], 41: ["fire_flight"], 67: ["fire_hit"],
           190: ["vault_lift"], 199: ["vault_hit"], 345: ["hymn"],
           349: ["chime"], 494: ["suppress", "break"]},
    "power-slash": {36: ["slash_draw"], 45: ["slash_hit", "slash_splash"]},
}


def verify(path, skill=None):
    takes = chapters(skill)
    seconds = TAKE_SECONDS * len(takes)
    info = json.loads(subprocess.check_output([
        "ffprobe", "-v", "error", "-show_streams", "-show_chapters", "-show_format", "-of", "json", path]))
    video, audio = info["streams"][:2]
    assert (video["width"], video["height"], video["codec_name"]) == (864, 1536, "h264")
    assert video["avg_frame_rate"] == f"{FPS}/1"
    assert (audio["channels"], audio["sample_rate"], audio["codec_name"]) == (2, "48000", "aac")
    for stream in (video, audio):
        assert abs(float(stream["duration"]) - seconds) < 0.002
    if skill:
        assert info["format"]["tags"]["title"] == takes[0]
    assert len(info["chapters"]) == len(takes)
    for i, chapter in enumerate(info["chapters"]):
        assert chapter["tags"]["title"] == takes[i]
        assert float(chapter["start_time"]) == TAKE_SECONDS * i
        assert float(chapter["end_time"]) == TAKE_SECONDS * (i + 1)

    decode = ["ffmpeg", "-v", "error", "-xerror", "-i", path]
    frames = subprocess.check_output(decode + [
        "-an", "-vf", "scale=108:192,format=gray", "-f", "rawvideo", "-"])
    gray = np.frombuffer(frames, dtype=np.uint8).reshape(-1, 192, 108)
    assert len(gray) == seconds * FPS
    for take in np.split(gray, len(takes)):
        arena = take[10:-10, 40:116]
        assert arena.mean(axis=(1, 2)).min() > 12 and arena.std(axis=0).mean() > 2

    data = subprocess.check_output(decode + ["-vn", "-f", "f32le", "-"])
    stereo = np.frombuffer(data, dtype="<f4").reshape(-1, 2)
    assert np.max(np.abs(stereo)) < 1.0, "Clipped audio"
    step = 48000 // FPS

    def right_share(frame):
        power = np.mean(stereo[frame*step:(frame+2)*step]**2, axis=0)
        assert power.sum() > 0, "Silent stereo sample"
        return power[1] / power.sum()

    if skill == "power-slash":
        # At thumbnail scale the arc enters above the fighters and finishes
        # below their feet. The contact flash alone cannot pass both checks.
        above = gray[:, 52:66, 37:76]
        below = gray[:, 92:110, 37:76]
        assert np.count_nonzero(above[47] > 160) > 10, "Missing upper sweep"
        assert np.count_nonzero(below[51] > 160) > 18, "Missing follow-through"
        assert np.count_nonzero(below[65] > 160) < 10, "Sweep did not fade"
        assert right_share(46) > right_share(37) + 0.05, "Impact must pan right from the buildup"
    else:
        assert right_share(43) < 1 / 2.2 and right_share(64) > 1.2 / 2.2, "Lost stereo movement"

    for frame, names in CUES[skill].items():
        for name in names:
            rate, sound = wavfile.read(Path(__file__).resolve().parents[2] / "assets" / "skill_audio" / (name + ".wav"))
            assert rate == 48000
            cue = sound[:4700].astype(float)
            window = stereo[(frame-2)*step:(frame+6)*step].sum(axis=1)
            if name == "slash_splash":
                # The source includes 34 ms of silence before its bright sparks.
                # Filter out the overlapping bass while preserving that delay.
                high = butter(3, 1250, "highpass", fs=rate, output="sos")
                cue = sosfilt(high, cue)
                window = sosfilt(high, window)
            start = np.argmax(correlate(window, cue, mode="valid"))
            score = np.corrcoef(window[start:start+len(cue)], cue)[0, 1]
            delta = start - 2 * step
            print(f"{name:14} {delta/48:+5.1f} ms    correlation {score:.2f}")
            assert score > 0.14 and abs(delta) < step, f"Missing or mistimed {name}"


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--skill", choices=SKILLS)
    parser.add_argument("movie", nargs="?", type=Path)
    args = parser.parse_args()
    verify(args.movie or default_output(args.skill), args.skill)
    print("Video, stereo movement and all cue timings passed.")
