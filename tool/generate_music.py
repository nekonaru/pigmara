"""Generates the cozy background music loop for Pigmara.

Run from the repository root:
    python tool/generate_music.py
"""

import math
import os
import struct
import wave

SAMPLE_RATE = 22050
BPM = 100
BEAT = 60.0 / BPM
BARS = 8
CHORDS = [
    [261.63, 329.63, 392.00],  # C
    [220.00, 261.63, 329.63],  # Am
    [174.61, 220.00, 261.63],  # F
    [196.00, 246.94, 293.66],  # G
]
MELODY = [
    [523.25, 659.25, 783.99, 1046.50],
    [440.00, 523.25, 659.25, 880.00],
    [349.23, 440.00, 523.25, 698.46],
    [392.00, 493.88, 587.33, 783.99],
]


def bell(t, freq, duration=1.2):
    env = math.exp(-t * 3.2)
    return env * (
        math.sin(2 * math.pi * freq * t)
        + 0.35 * math.sin(2 * math.pi * freq * 2 * t)
    )


def pad(t, freqs):
    value = 0.0
    for f in freqs:
        value += math.sin(2 * math.pi * f * t)
        value += 0.3 * math.sin(2 * math.pi * f * 0.5 * t)
    return value / (len(freqs) * 1.6)


def main():
    total = int(SAMPLE_RATE * BEAT * 4 * BARS)
    samples = [0.0] * total

    # Pad, one chord per two bars.
    for i in range(total):
        t = i / SAMPLE_RATE
        bar = int(t / (BEAT * 4))
        chord = CHORDS[(bar // 2) % len(CHORDS)]
        samples[i] += 0.22 * pad(t, chord)

    # Music box melody, one note per beat, chord tones walking up.
    note_len = BEAT * 0.5
    notes = int(BARS * 4 * 2)
    for n in range(notes):
        start = int(n * note_len * SAMPLE_RATE)
        bar = int(n * note_len / (BEAT * 4))
        chord = MELODY[(bar // 2) % len(MELODY)]
        freq = chord[n % len(chord)]
        length = int(SAMPLE_RATE * 0.9)
        for i in range(length):
            idx = start + i
            if idx >= total:
                break
            t = i / SAMPLE_RATE
            samples[idx] += 0.20 * bell(t, freq)

    # Soft bass on every bar start.
    for bar in range(BARS):
        start = int(bar * BEAT * 4 * SAMPLE_RATE)
        freq = CHORDS[(bar // 2) % len(CHORDS)][0] / 2
        length = int(SAMPLE_RATE * 1.4)
        for i in range(length):
            idx = start + i
            if idx >= total:
                break
            t = i / SAMPLE_RATE
            env = math.exp(-t * 2.2) * min(1.0, t * 60)
            samples[idx] += 0.16 * env * math.sin(2 * math.pi * freq * t)

    # Short fades at the loop seam.
    fade = int(SAMPLE_RATE * 0.05)
    for i in range(fade):
        k = i / fade
        samples[i] *= k
        samples[total - 1 - i] *= k

    peak = max(abs(s) for s in samples)
    gain = 0.35 / peak
    out_dir = os.path.join("android", "app", "src", "main", "assets", "music")
    os.makedirs(out_dir, exist_ok=True)
    path = os.path.join(out_dir, "cozy_loop.wav")
    with wave.open(path, "wb") as f:
        f.setnchannels(1)
        f.setsampwidth(2)
        f.setframerate(SAMPLE_RATE)
        f.writeframes(
            b"".join(
                struct.pack("<h", int(max(-1.0, min(1.0, s * gain)) * 30000))
                for s in samples
            )
        )
    print("wrote", path)


if __name__ == "__main__":
    main()
