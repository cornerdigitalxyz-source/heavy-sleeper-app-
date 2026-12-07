"""Synthesises Wakara's sleep sound loops.

Every sound is generated from noise and simple synthesis, so the app ships no
third-party recordings. Each file is a seamless loop: noise is shaped in the
frequency domain (which makes it periodic by construction), slow modulations
use whole cycles per loop, and short events (raindrops, crackles, chirps) wrap
around the loop end.

These are synthesised stand-ins. Real field recordings, licensed for
commercial use, can replace any file later without code changes, as long as
the file name stays the same and the file loops cleanly.

Run from the repo root: python3 tools/generate_sleep_sounds.py
Needs numpy only.
"""
import os
import wave

import numpy as np

SR = 22050          # mono, 16-bit; sleep sounds carry little above 10 kHz
SECONDS = 40        # loop length
N = SR * SECONDS
OUT = os.path.join(os.path.dirname(__file__), "..", "app", "assets", "sounds")

rng = np.random.default_rng(20261206)
t = np.arange(N) / SR
freqs = np.fft.rfftfreq(N, 1 / SR)


def shaped_noise(slope=0.0, lo=20.0, hi=10000.0, soft=1.0):
    """Periodic noise with power ~ 1/f^slope, band-limited to lo..hi Hz."""
    spec = rng.normal(size=freqs.size) + 1j * rng.normal(size=freqs.size)
    f = np.maximum(freqs, 1.0)
    mag = f ** (-slope / 2)
    # Smooth band edges (soft = octaves of roll-off).
    mag *= 1 / (1 + (lo / f) ** (4 / soft))
    mag *= 1 / (1 + (f / hi) ** (4 / soft))
    mag[0] = 0
    out = np.fft.irfft(spec * mag, n=N)
    return out / np.max(np.abs(out))


def band(x, lo, hi):
    """Periodic band-pass by FFT mask (keeps the loop seamless)."""
    s = np.fft.rfft(x)
    f = np.maximum(freqs, 1.0)
    s *= 1 / (1 + (lo / f) ** 4) / (1 + (f / hi) ** 4)
    return np.fft.irfft(s, n=N)


def lfo(cycles, phase=0.0):
    """Sine with a whole number of cycles per loop, range 0..1."""
    return 0.5 - 0.5 * np.cos(2 * np.pi * cycles * t / SECONDS + phase)


def add_event(buf, start, event):
    """Add a short event at a sample offset, wrapping past the loop end."""
    idx = (start + np.arange(event.size)) % N
    np.add.at(buf, idx, event)


def burst(ms, decay_ms, lo, hi):
    """A short filtered noise burst with an exponential decay."""
    n = int(SR * ms / 1000)
    x = rng.normal(size=n)
    spec = np.fft.rfft(x)
    f = np.maximum(np.fft.rfftfreq(n, 1 / SR), 1.0)
    spec *= 1 / (1 + (lo / f) ** 4) / (1 + (f / hi) ** 4)
    x = np.fft.irfft(spec, n=n)
    env = np.exp(-np.arange(n) / (SR * decay_ms / 1000))
    env[: min(n, 20)] *= np.linspace(0, 1, min(n, 20))
    return x * env / (np.max(np.abs(x)) + 1e-9)


def chirp(f0, f1, ms):
    n = int(SR * ms / 1000)
    tt = np.arange(n) / SR
    f = np.linspace(f0, f1, n)
    ph = 2 * np.pi * np.cumsum(f) / SR
    env = np.sin(np.pi * tt / tt[-1]) ** 2
    return np.sin(ph) * env


def normalise(x, peak=0.7):
    x = x - np.mean(x)
    return x * (peak / np.max(np.abs(x)))


# ---------------------------------------------------------------- sounds


def white():
    return shaped_noise(0.0, 30, 9500)


def pink():
    return shaped_noise(1.0, 25, 9500)


def brown():
    return shaped_noise(2.0, 20, 6000)


def rain():
    bed = band(shaped_noise(1.0, 300, 9000), 500, 8000) * 0.55
    bed *= 0.85 + 0.15 * lfo(3, 1.0)
    drops = np.zeros(N)
    for _ in range(SECONDS * 260):
        e = burst(rng.uniform(4, 14), rng.uniform(1, 4), 1500, 9000)
        add_event(drops, rng.integers(N), e * rng.uniform(0.02, 0.18))
    for _ in range(SECONDS * 6):  # a few heavier drops nearby
        e = burst(30, 8, 600, 5000)
        add_event(drops, rng.integers(N), e * rng.uniform(0.15, 0.35))
    return bed + drops


def thunderstorm():
    x = rain() * 0.8
    for start in (0.18, 0.66):
        s = int(N * start)
        n = int(SR * 9)
        rumble = shaped_noise(2.0, 25, 220)[:n]
        tt = np.arange(n) / SR
        env = (1 - np.exp(-tt / 0.35)) * np.exp(-tt / 2.6)
        env *= 1 + 0.4 * np.sin(2 * np.pi * 0.7 * tt)
        crack = burst(400, 120, 200, 4000) * 0.5
        add_event(x, s, normalise(rumble * env, 1.6))
        add_event(x, s + int(SR * 0.05), crack)
    return x


def ocean():
    low = shaped_noise(2.0, 30, 1500)
    high = band(shaped_noise(1.0, 200, 8000), 400, 7000)
    # Waves every ~8 s: a slow rise, a crest with more hiss, then a wash back.
    swell = lfo(5) ** 1.6
    swell2 = lfo(5, 0.6) ** 3
    return low * (0.25 + 0.75 * swell) + high * (0.08 + 0.55 * swell2)


def wind():
    x = np.zeros(N)
    for lo, hi, cyc in ((80, 300, 2), (250, 700, 3), (600, 1500, 5), (1200, 3000, 7)):
        g = 0.2 + 0.8 * lfo(cyc, rng.uniform(0, 6.28)) ** 2
        g *= 0.6 + 0.4 * lfo(cyc * 3 + 1, rng.uniform(0, 6.28))
        x += band(shaped_noise(1.0, 20, 6000), lo, hi) * g
    return x


def forest():
    leaves = band(shaped_noise(1.0, 200, 8000), 800, 6000) * 0.12
    leaves *= 0.6 + 0.4 * lfo(4, 0.3)
    air = shaped_noise(2.0, 40, 800) * 0.2
    birds = np.zeros(N)
    for _ in range(14):  # phrases of 2-5 chirps from a few "species"
        start = rng.integers(N)
        kind = rng.integers(3)
        for k in range(rng.integers(2, 6)):
            if kind == 0:
                c = chirp(3800, 2600, 90)
            elif kind == 1:
                c = chirp(2400, 4200, 60)
            else:
                c = chirp(3000, 3300, 140) * (0.5 + 0.5 * np.sin(np.linspace(0, 40, int(SR * 0.14))))
            add_event(birds, start + k * int(SR * rng.uniform(0.12, 0.25)), c * rng.uniform(0.08, 0.2))
    return leaves + air + birds


def fireplace():
    roar = shaped_noise(2.0, 30, 400) * 0.6
    roar *= 0.8 + 0.2 * lfo(6, 0.9)
    hiss = band(shaped_noise(1.0, 500, 7000), 1500, 6000) * 0.05
    crackles = np.zeros(N)
    for _ in range(SECONDS * 9):
        e = burst(rng.uniform(2, 8), rng.uniform(0.5, 2), 1000, 9000)
        add_event(crackles, rng.integers(N), e * rng.uniform(0.1, 0.6))
    for _ in range(SECONDS // 2):  # occasional pops
        e = burst(25, 6, 300, 6000)
        add_event(crackles, rng.integers(N), e * rng.uniform(0.4, 0.8))
    return roar + hiss + crackles


def fan():
    air = shaped_noise(1.5, 40, 5000)
    air = air + 0.6 * band(air, 300, 1200)  # a soft body resonance
    hum = np.zeros(N)
    for f, a in ((100, 0.05), (200, 0.025), (300, 0.012)):
        f = round(f * SECONDS) / SECONDS  # whole cycles per loop
        hum += a * np.sin(2 * np.pi * f * t)
    blade = 1 + 0.03 * np.sin(2 * np.pi * (round(18 * SECONDS) / SECONDS) * t)
    return air * blade + hum * 4


SOUNDS = {
    "white_noise": white,
    "pink_noise": pink,
    "brown_noise": brown,
    "rain": rain,
    "thunderstorm": thunderstorm,
    "ocean_waves": ocean,
    "wind": wind,
    "forest": forest,
    "fireplace": fireplace,
    "fan": fan,
}


def write_wav(path, x):
    pcm = np.clip(x, -1, 1)
    pcm = (pcm * 32767).astype("<i2")
    with wave.open(path, "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(pcm.tobytes())


def bell(freqs, seconds=1.2, gap=0.18):
    """Soft bell notes (sine plus a quiet octave) with a gentle attack."""
    n = int(SR * seconds)
    out = np.zeros(n + int(SR * gap) * len(freqs))
    for k, f in enumerate(freqs):
        tt = np.arange(n) / SR
        env = (1 - np.exp(-tt / 0.02)) * np.exp(-tt / 0.45)
        tone = np.sin(2 * np.pi * f * tt) + 0.25 * np.sin(2 * np.pi * 2 * f * tt)
        start = int(SR * gap) * k
        out[start:start + n] += tone * env
    return out / np.max(np.abs(out)) * 0.5


CUES = {
    "breathe_in": lambda: bell([440.0, 554.4]),   # rising: A4 then C#5
    "breathe_out": lambda: bell([554.4, 440.0]),  # falling
    "hold": lambda: bell([392.0], seconds=0.9),   # single soft G4
}


if __name__ == "__main__":
    cue_dir = os.path.join(OUT, "..", "cues")
    os.makedirs(cue_dir, exist_ok=True)
    for name, fn in CUES.items():
        write_wav(os.path.join(cue_dir, f"{name}.wav"), fn())
        print(f"cues/{name}.wav")
    os.makedirs(OUT, exist_ok=True)
    for name, fn in SOUNDS.items():
        x = fn()
        x = x - np.mean(x)
        # Match loudness (RMS) across sounds; soften rare peaks such as thunder.
        x = x * (0.12 / np.sqrt(np.mean(x ** 2)))
        x = np.tanh(x * 1.2) / 1.2
        # Check the loop seam: the jump from last to first sample should look
        # like any other sample-to-sample step.
        seam = abs(x[0] - x[-1])
        typical = np.percentile(np.abs(np.diff(x)), 99.9)
        assert seam <= typical, f"{name}: loop seam {seam:.3f} > {typical:.3f}"
        write_wav(os.path.join(OUT, f"{name}.wav"), x)
        print(f"{name}.wav")
