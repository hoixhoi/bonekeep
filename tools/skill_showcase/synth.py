"""Render the showcase's original mono samples at the Movie Maker mix rate.

Run python3 tools/skill_showcase/synth.py [output_directory] with NumPy and SciPy.
The source and its reflections stay together as Godot pans the moving 3D voice.
"""
import argparse
from pathlib import Path

import numpy as np
from scipy import signal
from scipy.io import wavfile

RATE = 48000


def timeline(duration):
    return np.arange(round(duration * RATE)) / RATE


def band(x, lo, hi):
    sos = signal.butter(3, (lo, hi), fs=RATE, btype="bandpass", output="sos")
    return signal.sosfilt(sos, x)


def noise(rng, t, lo, hi):
    wave = band(rng.standard_normal(t.size), lo, hi)
    return wave / wave.std()


def sine(t, hz):
    """Integrate a frequency sweep to avoid discontinuities."""
    if np.isscalar(hz):
        return np.sin(2 * np.pi * hz * t)
    return np.sin((2 * np.pi / RATE) * np.cumsum(hz))


def decay(t, length, attack=0.002):
    return (1 - np.exp(-t / attack)) * np.exp(-t / length)


def mix(out, start, part):
    i = round(start * RATE)
    n = min(part.size, out.size - i)
    out[i:i + n] += part[:n]


def room(rng, x, wet):
    """Early wall reflections, then a darker diffuse tail of up to two seconds."""
    t = timeline(2)
    impulse = noise(rng, t, 200, 5200) * decay(t, 0.35, 0.05)
    impulse /= np.linalg.norm(impulse)
    for at, level in [(0.059, 0.58), (0.139, -0.48), (0.239, 0.34), (0.411, 0.21)]:
        impulse[round(at * RATE)] += level
    return x + wet * signal.fftconvolve(band(x, 140, 8800), impulse)[:x.size]


def fire(rng):
    t = timeline(0.55)
    rise = np.interp(t, [0, 0.166, 0.29, 0.41, 0.55], [0, 0.44, 1, 0.14, 0])
    charge = rise * (0.5 * noise(rng, t, 110, 680) + 0.12 * noise(rng, t, 1500, 8000)
                     + sine(t, 66 + 740 * t**2) + 0.35 * sine(t, 210 + 2400 * t**2))
    yield "fire_charge", charge, 0.54, 0.16

    t = timeline(1.6)
    flicker = 0.84 + 0.15 * sine(t, 11) + 0.12 * noise(rng, t, 15, 37)
    jet = 0.57 * noise(rng, t, 65, 275) + 0.29 * noise(rng, t, 250, 1100)
    jet += 0.11 * noise(rng, t, 1800, 9000) + 0.32 * sine(t, 127 - 29 * t)
    yield "fire_flight", jet * flicker * (0.55 + decay(t, 0.28)), 0.51, 0

    t = timeline(2.4)
    blast = 1.7 * sine(t, 47 + 134 * np.exp(-t * 26)) * decay(t, 0.36)
    blast += 0.72 * sine(t, 91 + 78 * np.exp(-t * 9)) * decay(t, 0.31)
    blast += 1.05 * noise(rng, t, 40, 185) * decay(t, 0.46, 0.021)
    blast += 0.74 * noise(rng, t, 180, 2250) * decay(t, 0.19)
    blast += 0.46 * noise(rng, t, 1200, 10000) * decay(t, 0.044)
    # Small, separated ember pops extend the transient into the tail.
    spark = timeline(0.06)
    for _ in range(64):
        delay = rng.uniform(0.045, 1.25)
        mix(blast, delay, noise(rng, spark, 1900, 9200) * decay(spark, 0.008, 0.0003)
            * rng.uniform(0.07, 0.44) * np.exp(-delay * 2.7))
    yield "fire_hit", blast, 0.89, 0.29


def crystals(rng, x, amount):
    t = timeline(0.62)
    for _ in range(amount):
        start = min(0.85, rng.exponential(0.23))
        hz = rng.uniform(1250, 4400)
        partials = sine(t, hz) + 0.46 * sine(t, hz * 1.46) + 0.21 * sine(t, hz * 2.31)
        mix(x, start, partials * decay(t, rng.uniform(0.025, 0.104), 0.0006)
            * rng.uniform(0.054, 0.26) * np.exp(-start * 1.5))


def vault(rng):
    t = timeline(0.43)
    peak = np.interp(t, [0, 0.09, 0.18, 0.32, 0.43], [0, 0.8, 0.46, 1, 0])
    pitch = np.interp(t, [0, 0.14, 0.2, 0.32, 0.43], [235, 863, 890, 145, 96])
    lift = (0.24 * sine(t, pitch) + 0.08 * sine(t, pitch * 2.01)
            + 0.43 * noise(rng, t, 180, 890) + 0.19 * noise(rng, t, 1100, 7500))
    yield "vault_lift", peak * lift, 0.57, 0

    t = timeline(2.3)
    ice = 1.48 * sine(t, 50 + 194 * np.exp(-t * 32)) * decay(t, 0.24)
    ice += 0.77 * noise(rng, t, 48, 150) * decay(t, 0.32)
    ice += 0.76 * noise(rng, t, 440, 7800) * decay(t, 0.055)
    ice += 0.44 * noise(rng, t, 150, 780) * decay(t, 0.13)
    crystals(rng, ice, 33)
    for i, hz in enumerate((587.33, 880, 1174.66, 1760)):
        mix(ice, 0.039 * i, 0.127 * sine(t, hz) * decay(t, 0.33))
    yield "vault_hit", ice, 0.86, 0.35


def hymn(rng):
    t = timeline(2.63)
    song = 0.38 * sine(t, 73.416) * decay(t, 0.43, 0.028)
    # D major add9. Upper harmonics decay quickly, with slight string stiffness.
    for i, root in enumerate((146.83, 220, 293.66, 369.99, 440, 659.26, 880, 1174.66)):
        pluck = 0.14 * noise(rng, t, 680, 5000) * decay(t, 0.014, 0.0007)
        for n, level in enumerate((1, 0.49, 0.26, 0.13, 0.09, 0.04), 1):
            freq = root * n * (1 + 0.00009 * n * n)
            pluck += level * sine(t, freq) * decay(t, (0.54 - i * 0.022) / n**0.72)
        mix(song, i * 0.073, pluck * (0.75 - 0.037 * i))
    for hz in (293.66, 369.99, 440, 659.26):
        song += 0.23 * (sine(t, hz - 1.1) + sine(t, hz + 1.1)) * decay(t, 0.67, 0.28)
    yield "hymn", song, 0.68, 0.39

    t = timeline(1.43)
    bell = sine(t, 1174.66) * decay(t, 0.25)
    bell += 0.42 * sine(t, 2355) * decay(t, 0.13) + 0.23 * sine(t, 3383) * decay(t, 0.09)
    yield "chime", bell, 0.12, 0.36


def suppress(rng):
    t = timeline(1.95)
    shots = np.zeros_like(t)
    for i, at in enumerate((0, 0.067, 0.135)):
        punch = 1.5 * sine(t, 75 + 320 * np.exp(-t * 95)) * decay(t, 0.056, 0.0006)
        punch += 0.74 * noise(rng, t, 260, 1800) * decay(t, 0.041, 0.0004)
        punch += 0.42 * noise(rng, t, 2200, 9100) * decay(t, 0.018, 0.0002)
        punch += 0.28 * sine(t, 300 + (1800 - i * 200) * np.exp(-t * 46)) * decay(t, 0.062)
        mix(shots, at, punch * (1 - 0.08 * i))
    yield "suppress", shots, 0.73, 0.27

    t = timeline(2.06)
    # An immediate pitched break, then glass fragments outlasting the volley.
    crack = 0.39 * noise(rng, t, 920, 6100) * decay(t, 0.06)
    crack += sine(t, 83 + 876 * np.exp(-t * 11)) * decay(t, 0.18)
    crack += 0.66 * sine(t, 52 + 120 * np.exp(-t * 22)) * decay(t, 0.28)
    crystals(rng, crack, 26)
    yield "break", crack, 0.51, 0.41


def slash(rng):
    # A rising open fifth broadens into a rush of air just before release.
    t = timeline(0.32)
    rise = np.interp(t, [0, 0.042, 0.173, 0.276, 0.32], [0, 0.17, 0.36, 1, 0.14])
    pitch = 110 * 2 ** (1.52 * (t / 0.30)**1.8)
    draw = 0.47 * sine(t, pitch) + 0.22 * sine(t, pitch * 1.501)
    draw += 0.11 * sine(t, pitch * 4.02) + 0.32 * noise(rng, t, 130, 740)
    draw += (t / 0.30)**3 * (0.49 * noise(rng, t, 780, 3800) + 0.16 * noise(rng, t, 4300, 10500))
    yield "slash_draw", draw * rise, 0.55, 0.12

    # A short, bright cut followed by a pitched thump. Let the paired metal
    # partials drift apart above the rumble as the initial rush subsides.
    t = timeline(2.1)
    hit = 0.89 * noise(rng, t, 3000, 12500) * decay(t, 0.021, 0.0003)
    hit += 0.66 * noise(rng, t, 460, 2900) * decay(t, 0.069, 0.001)
    hit += 0.37 * sine(t, 390 + 4400 * np.exp(-t * 39)) * decay(t, 0.043, 0.0006)
    body = 55 + 162 * np.exp(-t * 38)
    hit += (1.44 * sine(t, body) + 0.62 * sine(t, body * 2.014)) * decay(t, 0.29, 0.007)
    hit += 0.52 * noise(rng, t, 44, 165) * decay(t, 0.39, 0.023)
    for hz, level, length in [(660, 0.18, 0.41), (1318, 0.16, 0.36),
                              (2137, 0.11, 0.25), (3569, 0.068, 0.19)]:
        pair = sine(t, hz) + 0.66 * sine(t, hz * 1.0045)
        hit += level * pair * decay(t, length, 0.006)
    yield "slash_hit", hit, 0.88, 0.38

    # The secondary hit shares the release tick. Delay the spark cluster
    # within the sample so its brightest notes follow the primary transient.
    t = timeline(1.2)
    splash = np.zeros_like(t)
    shimmer = 0.57 * sine(t, 988 + 2400 * np.exp(-t * 55)) * decay(t, 0.077)
    shimmer += 0.33 * noise(rng, t, 1300, 8200) * decay(t, 0.078)
    mix(splash, 0.034, shimmer)
    spark = timeline(0.15)
    for _ in range(24):
        at = 0.042 + min(0.48, rng.exponential(0.129))
        glint = sine(spark, rng.uniform(1550, 4700)) + 0.57 * noise(rng, spark, 2800, 9400)
        mix(splash, at, glint * decay(spark, 0.012, 0.0004) * 0.47 * np.exp(-at * 3))
    yield "slash_splash", splash, 0.24, 0.32


def render(folder):
    folder.mkdir(parents=True, exist_ok=True)
    for seed, group in enumerate((fire, vault, hymn, suppress, slash), 493):
        rng = np.random.default_rng(seed)
        for name, wave, level, wet in group(rng):
            if wet:
                wave = room(rng, wave, wet)
            wave = band(wave, 32, 15500)
            wave = np.tanh(wave * (1.65 / np.max(np.abs(wave))))
            wave[-2400:] *= np.linspace(1, 0, 2400)
            pcm = np.rint(wave * (32767 * level / np.max(np.abs(wave)))).astype(np.int16)
            wavfile.write(folder / (name + ".wav"), RATE, pcm)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("output", nargs="?", type=Path, default=Path(__file__).parent / "audio")
    render(parser.parse_args().output)
