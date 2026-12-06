"""Generates the built-in alarm sounds as short seamless loops (16-bit mono WAV).

Run: python3 tools/generate_alarm_sounds.py
Output: packages/alarm_engine/android/src/main/res/raw/*.wav
All sounds are synthesised here, so there are no licensing questions.
"""
import os
import wave

import numpy as np

RATE = 22050
OUT = os.path.join(os.path.dirname(__file__), "..", "packages", "alarm_engine",
                   "android", "src", "main", "res", "raw")


def envelope(n, attack=0.01, release=0.3):
    t = np.arange(n) / RATE
    env = np.minimum(1.0, t / attack) * np.exp(-t / release)
    return env


def tone(freq, seconds, harmonics=(1.0,), attack=0.01, release=0.3):
    n = int(RATE * seconds)
    t = np.arange(n) / RATE
    wave_ = sum(a * np.sin(2 * np.pi * freq * (i + 1) * t) for i, a in enumerate(harmonics))
    return wave_ * envelope(n, attack, release)


def silence(seconds):
    return np.zeros(int(RATE * seconds))


def gentle_chimes():
    notes = [523.25, 659.25, 783.99, 1046.5]  # C major arpeggio
    parts = []
    for f in notes:
        parts.append(tone(f, 0.6, harmonics=(1.0, 0.3, 0.1), release=0.5))
    parts.append(silence(1.0))
    return np.concatenate(parts) * 0.6


def rising_bells():
    parts = []
    for i, f in enumerate([660, 740, 830, 880, 990, 1100]):
        parts.append(tone(f, 0.35, harmonics=(1.0, 0.5, 0.25), release=0.25) * (0.6 + 0.08 * i))
    parts.append(silence(0.4))
    return np.concatenate(parts)


def klaxon():
    seconds = 0.5
    n = int(RATE * seconds)
    t = np.arange(n) / RATE
    square = np.sign(np.sin(2 * np.pi * 440 * t)) * 0.5 + np.sign(np.sin(2 * np.pi * 554 * t)) * 0.5
    burst = square * 0.8
    gap = silence(0.15)
    return np.concatenate([burst, gap, burst, gap])


def emergency_siren():
    seconds = 2.0
    n = int(RATE * seconds)
    t = np.arange(n) / RATE
    # Sweep 600 -> 1400 -> 600 Hz; phase-continuous so the loop is seamless.
    freq = 1000 + 400 * np.sin(2 * np.pi * 0.5 * t - np.pi / 2)
    phase = 2 * np.pi * np.cumsum(freq) / RATE
    return np.sign(np.sin(phase)) * 0.85


def write(name, samples):
    samples = np.clip(samples, -1.0, 1.0)
    data = (samples * 32000).astype("<i2").tobytes()
    with wave.open(os.path.join(OUT, name + ".wav"), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(RATE)
        w.writeframes(data)


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    write("gentle_chimes", gentle_chimes())
    write("rising_bells", rising_bells())
    write("klaxon", klaxon())
    write("emergency_siren", emergency_siren())
    print("wrote sounds to", os.path.abspath(OUT))
