"""Generates the small synthesized sound effects used by Pigmara.

Run from the repository root:
    python tool/generate_sfx.py
"""

import math
import os
import struct
import wave

SAMPLE_RATE = 44100


def envelope(t, duration, attack=0.01, release=0.09):
    if t < attack:
        return t / attack
    if t > duration - release:
        return max(0.0, (duration - t) / release)
    return 1.0


def tone(freq, t, phase=0.0):
    return math.sin(2 * math.pi * freq * t + phase)


def write_wav(name, samples):
    out_dir = os.path.join("android", "app", "src", "main", "assets", "sfx")
    os.makedirs(out_dir, exist_ok=True)
    path = os.path.join(out_dir, name + ".wav")
    with wave.open(path, "wb") as f:
        f.setnchannels(1)
        f.setsampwidth(2)
        f.setframerate(SAMPLE_RATE)
        frames = b"".join(
            struct.pack("<h", int(max(-1.0, min(1.0, s)) * 26000)) for s in samples
        )
        f.writeframes(frames)
    print("wrote", path)


def make(name, duration, fn):
    count = int(SAMPLE_RATE * duration)
    samples = []
    for i in range(count):
        t = i / SAMPLE_RATE
        samples.append(fn(t, duration) * envelope(t, duration))
    write_wav(name, samples)


def main():
    make("tap", 0.09, lambda t, d: 0.5 * tone(900 + 500 * t / d, t))
    make(
        "pop",
        0.12,
        lambda t, d: 0.45 * tone(520 - 260 * t / d, t)
        + 0.15 * tone(780 - 300 * t / d, t),
    )
    make(
        "match",
        0.32,
        lambda t, d: 0.35 * tone(660 if t < 0.12 else 990, t)
        + 0.15 * tone(1320, t),
    )
    make(
        "win",
        0.55,
        lambda t, d: 0.3
        * (
            tone(523.25, t) * (t < 0.14)
            + tone(659.25, t) * (0.14 <= t < 0.28)
            + tone(783.99, t) * (0.28 <= t < 0.42)
            + tone(1046.5, t) * (t >= 0.42)
        ),
    )
    make(
        "fail",
        0.45,
        lambda t, d: 0.35 * tone(330 - 130 * t / d, t) + 0.1 * tone(220, t),
    )
    make(
        "booster",
        0.3,
        lambda t, d: 0.28 * tone(500 + 900 * t / d, t)
        + 0.12 * tone(1000 + 1200 * t / d, t),
    )
    make(
        "coin",
        0.14,
        lambda t, d: 0.3 * tone(1200, t) + 0.2 * tone(1800, t),
    )


if __name__ == "__main__":
    main()
