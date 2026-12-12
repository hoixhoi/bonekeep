"""Check an encoded movie against the four takes and original sound cues."""
import argparse
import json
from pathlib import Path
import subprocess

import numpy as np
from scipy.io import wavfile
from scipy.signal import correlate

from render import FPS, ROOT, SECONDS, TAKES

# First onset of each source, in output frames. The first chime plays at unity
# pitch. Subsequent harmony notes use the same sample at different pitches.
CUES = {30: ["fire_charge"], 41: ["fire_flight"], 67: ["fire_hit"],
        190: ["vault_lift"], 199: ["vault_hit"], 345: ["hymn"],
        349: ["chime"], 494: ["suppress", "break"]}


def verify(path):
    info = json.loads(subprocess.check_output([
        "ffprobe", "-v", "error", "-show_streams", "-show_chapters", "-of", "json", path]))
    video, audio = info["streams"][:2]
    assert (video["width"], video["height"], video["codec_name"]) == (864, 1536, "h264")
    assert video["avg_frame_rate"] == f"{FPS}/1"
    assert (audio["channels"], audio["sample_rate"], audio["codec_name"]) == (2, "48000", "aac")
    for stream in (video, audio):
        assert abs(float(stream["duration"]) - SECONDS) < 0.002
    assert len(info["chapters"]) == len(TAKES)
    for i, chapter in enumerate(info["chapters"]):
        assert chapter["tags"]["title"] == TAKES[i]
        assert float(chapter["start_time"]) == 5 * i
        assert float(chapter["end_time"]) == 5 * (i + 1)

    decode = ["ffmpeg", "-v", "error", "-xerror", "-i", path]
    frames = subprocess.check_output(decode + [
        "-an", "-vf", "scale=108:192,format=gray", "-f", "rawvideo", "-"])
    gray = np.frombuffer(frames, dtype=np.uint8).reshape(-1, 192, 108)
    assert len(gray) == SECONDS * FPS
    for i in range(len(TAKES)):
        arena = gray[i*150+10:(i+1)*150-10, 40:116]
        assert arena.mean(axis=(1, 2)).min() > 12 and arena.std(axis=0).mean() > 2

    data = subprocess.check_output(decode + ["-vn", "-f", "f32le", "-"])
    stereo = np.frombuffer(data, dtype="<f4").reshape(-1, 2)
    assert np.max(np.abs(stereo)) < 1.0, "Clipped audio"
    step = 48000 // FPS
    # Check movement from the Wizard on the left to the enemy on the right.
    for frame, side in [(43, 0), (64, 1)]:
        power = np.mean(stereo[frame*step:(frame+2)*step]**2, axis=0)
        assert power[side] > 1.2 * power[1-side], "Lost stereo movement"

    for frame, names in CUES.items():
        for name in names:
            rate, sound = wavfile.read(Path(__file__).parent / "audio" / (name + ".wav"))
            assert rate == 48000
            cue = sound[:4700].astype(float)
            window = stereo[(frame-2)*step:(frame+6)*step].sum(axis=1)
            start = np.argmax(correlate(window, cue, mode="valid"))
            score = np.corrcoef(window[start:start+len(cue)], cue)[0, 1]
            delta = start - 2 * step
            print(f"{name:14} {delta/48:+5.1f} ms    correlation {score:.2f}")
            assert score > 0.14 and abs(delta) < step, f"Missing or mistimed {name}"


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("movie", nargs="?", type=Path, default=ROOT / "recordings/v29-skill-showcase.mp4")
    verify(parser.parse_args().movie)
    print("Video, stereo movement and all nine cue timings passed.")
