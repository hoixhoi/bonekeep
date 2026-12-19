"""Render original mono skill sounds at the Movie Maker mix rate.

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


# Remaining skills draw from a small set of acoustic layers. Each recipe
# supplies the timing, tuning, timbre and spatial tail of its own gesture.
def thud(rng, t, root, length):
    hz = root * (1 + 3.2 * np.exp(-t * 44))
    body = sine(t, hz) + 0.41 * sine(t, hz * 1.97)
    rasp = noise(rng, t, root, root * 4) * 0.34
    return (body + rasp) * decay(t, length, 0.003)


def strike(rng, t, root, length):
    """Resonant metal with a brief, noisy contact."""
    metal = 0.55 * noise(rng, t, 1800, 10900) * decay(t, 0.018, 0.0005)
    for ratio, level in [(1, 0.9), (1.48, 0.38), (2.79, 0.31), (4.09, 0.19), (5.43, 0.13)]:
        pair = sine(t, root * ratio) + 0.58 * sine(t, root * ratio * 1.006)
        metal += level * pair * decay(t, length / ratio**0.65, 0.0008)
    return metal


def swoop(rng, t, start, end, length):
    hz = end + (start - end) * np.exp(-1.7 * t / length)
    air = 0.57 * noise(rng, t, 160, 1350) + 0.23 * noise(rng, t, 1150, 7800)
    return (sine(t, hz) * 0.56 + air) * decay(t, length, 0.22 * length)


def droplets(rng, out, count, duration, pitch):
    t = timeline(0.18)
    for _ in range(count):
        start = rng.uniform(0, duration)
        hz = pitch * rng.uniform(0.6, 1.8) * (1 + 0.8 * (1 - np.exp(-t * 36)))
        bubble = sine(t, hz) * decay(t, rng.uniform(0.011, 0.046), 0.001)
        mix(out, start, bubble * 0.35 * np.exp(-start / duration))


def wards(rng):
    # The Warrior locks a shield. The Paladin summons a more resonant barrier.
    t = timeline(1.92)
    lock = strike(rng, t, 241, 0.26) + thud(rng, t, 72, 0.15)
    mix(lock, 0.071, 0.64 * strike(rng, t, 483, 0.13))
    yield "skill_1", lock, 0.74, 0.26
    dome = strike(rng, t, 146.83, 0.61) + 0.75 * swoop(rng, t, 180, 880, 0.18)
    for i, hz in enumerate([440, 587, 880]):
        mix(dome, i * 0.062, 0.35 * sine(t, hz) * decay(t, 0.43))
    yield "skill_9", dome, 0.68, 0.41

    # A ringing katana catch contrasts with the Monk's beating temple bowl.
    catch = 1.2 * thud(rng, t, 92, 0.1) + strike(rng, t, 987.77, 0.35)
    mix(catch, 0.039, 0.65 * strike(rng, t, 1480, 0.26))
    yield "skill_17", catch, 0.71, 0.32
    bowl = strike(rng, t, 220, 0.63) + 0.87 * thud(rng, t, 55, 0.27)
    bowl += (sine(t, 659.26) + sine(t, 661.7)) * decay(t, 0.5, 0.073)
    yield "skill_27", bowl, 0.67, 0.45

    # Dashes each leave a different airborne signature.
    leaves = swoop(rng, t, 310, 112, 0.11)
    mix(leaves, 0.096, 0.66 * swoop(rng, t, 610, 154, 0.12))
    leaves += 0.25 * noise(rng, t, 3400, 8600) * decay(t, 0.26) * sine(t, 17)
    yield "skill_6", leaves, 0.62, 0.24
    shadow = swoop(rng, t, 1550, 74, 0.18) + 0.9 * thud(rng, t, 56, 0.18)
    mix(shadow, 0.13, 0.43 * swoop(rng, t, 68, 740, 0.15))
    yield "skill_11", shadow, 0.7, 0.35
    # Pulse and detune the harmonics together to create a rough growl.
    growl = 98 + 18 * sine(t, 6) - 34 * np.minimum(t, 1.3)
    fang = sum(sine(t, n * growl) * n**-0.42 for n in range(1, 10))
    fang = fang * (1 + 0.56 * sine(t, 23)) * decay(t, 0.22, 0.035)
    yield "skill_23", fang + 1.6 * swoop(rng, t, 319, 107, 0.21), 0.75, 0.3
    wing = 0.43 * strike(rng, t, 880, 0.45)
    for i in range(3):
        mix(wing, i * 0.113, swoop(rng, t, 127, 660 + 110 * i, 0.11) * (1 - i * 0.21))
    yield "skill_25", wing, 0.68, 0.35


def restoration(rng):
    # Bright upper voices share Hymn's D major palette. Individual arpeggios
    # have distinct chord shapes, envelopes and ornaments.
    t = timeline(2.18)
    for skill, notes, step in [
        (4, [587, 740, 880, 1175], 0.065),       # Cleric • Recover
        (5, [294, 440, 587, 880, 1175], 0.024),  # Holy Shield
        (13, [392, 494, 740, 784, 988], 0.096),  # Druid • Recover
        (20, [220, 294, 370, 440, 660, 880], 0.046),
        (21, [196, 294, 392, 587, 784], 0.075),
        (29, [330, 494, 659, 988, 1318], 0.051),
        (37, [147, 220, 294, 440, 587, 740], 0.062),
    ]:
        bass = notes[0] / 2**np.floor(np.log2(notes[0] / 64))
        music = (0.59 * sine(t, bass) + 0.33 * sine(t, 2 * bass)) * decay(t, 0.36, 0.019)
        for i, hz in enumerate(notes):
            key = sine(t, hz) + 0.38 * sine(t, hz * 2.003) + 0.16 * sine(t, hz * 4.02)
            tone = key * decay(t, 0.39 - 0.027 * i, 0.003)
            if skill in (20, 21, 37):
                # Slight pitch beating beneath each pluck. Brass for Valor.
                pad = sine(t, hz - 1.15) + sine(t, hz + 1.15)
                if skill == 37:
                    pad += sine(t, hz * 3) + 0.48 * sine(t, hz * 5)
                tone += 0.38 * pad * decay(t, 0.56, 0.074)
            mix(music, i * step, tone * (0.68 - 0.055 * i))
        if skill == 5:
            music += 0.4 * strike(rng, t, 293.66, 0.39)
        elif skill == 13:
            music += 0.16 * noise(rng, t, 940, 3400) * decay(t, 0.26, 0.061)
            droplets(rng, music, 13, 0.49, 1270)
        elif skill == 21:
            crystals(rng, music, 17)
        elif skill == 29:
            droplets(rng, music, 47, 0.76, 610)
            music += 0.14 * noise(rng, t, 2200, 10400) * decay(t, 0.25, 0.018)
        elif skill == 37:
            for start in (0, 0.245, 0.37):
                mix(music, start, thud(rng, t, 73, 0.16))
        yield f"skill_{skill}", music, 0.65, 0.37


def melee(rng):
    t = timeline(2.02)
    # Holy Smite, paired daggers and the Samurai's three accelerating cuts.
    smite = 1.4 * thud(rng, t, 49, 0.28) + strike(rng, t, 293.66, 0.48)
    smite += 0.43 * sine(t, 880) * decay(t, 0.46, 0.019)
    yield "skill_8", smite, 0.81, 0.38
    for skill, times in [(10, (0, 0.086)), (16, (0, 0.119, 0.202))]:
        cut = thud(rng, t, 82 if skill == 10 else 61, 0.18)
        for i, at in enumerate(times):
            hz = (1440 if skill == 10 else 710) * 1.13**i
            blade = strike(rng, t, hz, 0.1) + 1.26 * swoop(rng, t, hz, 130, 0.065)
            mix(cut, at, blade)
        yield f"skill_{skill}", cut, 0.77, 0.26
    lash = swoop(rng, t, 270, 1540, 0.05)
    crack = noise(rng, t, 710, 11800) * decay(t, 0.029, 0.0002)
    mix(lash, 0.027, 1.13 * crack + 1.6 * thud(rng, t, 103, 0.12))
    yield "skill_22", lash, 0.8, 0.32
    meteor = 1.53 * thud(rng, t, 46, 0.36) + 0.86 * noise(rng, t, 48, 200) * decay(t, 0.48)
    meteor += noise(rng, t, 230, 4100) * decay(t, 0.076, 0.001)
    for _ in range(12):
        at = rng.uniform(0.037, 0.43)
        mix(meteor, at, thud(rng, t, rng.uniform(90, 280), 0.031) * (0.65 - at))
    yield "skill_26", meteor, 0.86, 0.29
    thrust = thud(rng, t, 57, 0.25) + 0.72 * strike(rng, t, 739, 0.23)
    thrust += 0.55 * swoop(rng, t, 2400, 376, 0.094)
    crystals(rng, thrust, 32)
    yield "skill_32", thrust, 0.8, 0.36


def spells(rng):
    t = timeline(2.15)
    # Disrupt variants. Crackling thunder, concussion and a gust of hail.
    thunder = thud(rng, t, 46, 0.29) + 0.91 * noise(rng, t, 52, 234) * decay(t, 0.51, 0.057)
    for at in (0, 0.023, 0.054, 0.18):
        mix(thunder, at, noise(rng, t, 410, 9100) * decay(t, 0.034, 0.0004) * (1 - 3 * at))
    yield "skill_3", thunder, 0.82, 0.4
    boom = 1.46 * thud(rng, t, 58, 0.31) + noise(rng, t, 102, 1250) * decay(t, 0.14)
    boom += 0.74 * strike(rng, t, 498, 0.13)
    yield "skill_15", boom, 0.82, 0.32
    blizzard = swoop(rng, t, 310, 650, 0.4) * (0.8 + 0.2 * sine(t, 7))
    blizzard += 0.63 * noise(rng, t, 640, 6600) * decay(t, 0.17, 0.004)
    blizzard += 0.81 * thud(rng, t, 69, 0.2)
    crystals(rng, blizzard, 51)
    yield "skill_19", blizzard, 0.73, 0.43
    # A rising rune cycle, an unstable descending Hex and a crystalline trap.
    sigil = thud(rng, t, 66, 0.25)
    for i, hz in enumerate([440, 659, 880, 1318, 1760]):
        mix(sigil, i * 0.048, 0.46 * strike(rng, t, hz, 0.3))
    crystals(rng, sigil, 21)
    yield "skill_34", sigil, 0.74, 0.38
    hex_burst = thud(rng, t, 48, 0.33) + 0.8 * swoop(rng, t, 1350, 92, 0.27)
    for hz in (165, 196, 247, 311):
        glide = hz * (1 + 1.57 * np.exp(-t * 17)) + 3 * sine(t, 9)
        hex_burst += sine(t, glide) * decay(t, 0.31, 0.037) * 0.37
    yield "skill_35", hex_burst, 0.77, 0.46
    trap = thud(rng, t, 77, 0.17) + strike(rng, t, 465, 0.12)
    for i, hz in enumerate([1300, 895, 1410, 1175]):
        mix(trap, 0.042 + i * 0.028, 0.48 * strike(rng, t, hz, 0.078))
    crystals(rng, trap, 23)
    yield "skill_39", trap, 0.72, 0.29


def projectiles(rng):
    # The moving voice carries the leading transient plus a soft sustained
    # flight sound. Contact on each target gets its own positional voice.
    t = timeline(1.45)
    for skill, pitch, root in [(7, 830, 97), (12, 240, 67), (14, 710, 112), (18, 1175, 74),
                               (24, 659, 83), (28, 390, 96), (30, 1820, 62), (38, 1030, 89)]:
        air = 0.19 * noise(rng, t, 480, 3700) + 0.084 * sine(t, pitch * (0.56 - 0.18 * t))
        flight = air * decay(t, 0.64, 0.018) + swoop(rng, t, pitch, pitch / 4, 0.13)
        impact = thud(rng, t, root, 0.15) + 0.43 * noise(rng, t, 240, 2900) * decay(t, 0.046)
        if skill in (7, 38):  # Multi Shot and Piercing Bolt
            for i in range(3):
                twang = sine(t, pitch * (0.39 + i * 0.08 + 0.18 * np.exp(-54 * t)))
                mix(flight, 0.031 * i, twang * decay(t, 0.059, 0.0005))
            if skill == 38:
                flight += 0.56 * strike(rng, t, 659, 0.11)
                crystals(rng, impact, 20)
        elif skill == 12:  # twisting roots, then snapping twigs
            flight += 0.46 * noise(rng, t, 140, 2000) * decay(t, 0.25) * sine(t, 19)
            for i in range(13):
                snap = noise(rng, t, 440, 7800) * decay(t, 0.013, 0.0002)
                mix(impact, rng.uniform(0, 0.18), 0.48 * snap)
        elif skill in (14, 30):
            flight += thud(rng, t, 82 if skill == 14 else 54, 0.11)
            flight += 0.74 * noise(rng, t, 350, 8900) * decay(t, 0.039, 0.0005)
            if skill == 30:
                impact += 0.91 * swoop(rng, t, 2520, 176, 0.13)
                impact += 0.58 * strike(rng, t, 1108, 0.31)
            else:
                impact += 0.67 * noise(rng, t, 120, 510) * decay(t, 0.1)
        elif skill == 18:
            flight += 0.54 * strike(rng, t, 1175, 0.27)
            crystals(rng, impact, 44)
            impact += 0.46 * noise(rng, t, 2300, 9600) * decay(t, 0.07)
        elif skill == 24:
            flight += 0.69 * swoop(rng, t, 440, 1175, 0.18)
            impact += 0.65 * strike(rng, t, 440, 0.35) + 0.33 * sine(t, 659) * decay(t, 0.28)
        elif skill == 28:
            droplets(rng, flight, 18, 0.39, 540)
            droplets(rng, impact, 76, 0.8, 403)
            impact += 0.34 * noise(rng, t, 2200, 10300) * decay(t, 0.28, 0.04)
            crystals(rng, impact, 13)
        yield f"launch_{skill}", flight, 0.61, 0.17
        # Three independently placed hits can land on the very same tick.
        yield f"skill_{skill}", impact, 0.42 if skill in (7, 14, 38) else 0.75, 0.31


def render(folder):
    folder.mkdir(parents=True, exist_ok=True)
    groups = (fire, vault, hymn, suppress, slash, wards, restoration, melee, spells, projectiles)
    for seed, group in enumerate(groups, 493):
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
    parser.add_argument("output", nargs="?", type=Path, default=Path(__file__).resolve().parents[2] / "assets" / "skill_audio")
    render(parser.parse_args().output)
