#!/usr/bin/env python3
"""Apply a salvaged space-beacon radio filter (bandpass + static crackle + hollow reverb) to a WAV voiceover.

Usage:
    python3 tools/filter_beacon_audio.py input.wav assets/audio/beacons/beacon_01.wav
"""
import math
import random
import struct
import sys
import wave
from pathlib import Path

def filter_beacon_wav(src_path: str, dst_path: str):
    with wave.open(src_path, "rb") as wf:
        sr = wf.getframerate()
        nch = wf.getnchannels()
        sw = wf.getsampwidth()
        raw = wf.readframes(wf.getnframes())

    if sw != 2:
        raise ValueError("Expected 16-bit PCM WAV")
    vals = struct.unpack(f"<{len(raw)//2}h", raw)
    mono = [vals[i] / 32768.0 for i in range(0, len(vals), nch)]

    # Bandpass (320 Hz – 2900 Hz) for comms transmission feel
    def hp(xs, fc):
        rc = 1.0 / (2.0 * math.pi * fc)
        a = rc / (rc + 1.0 / sr)
        out, y, px = [], 0.0, 0.0
        for x in xs:
            y = a * (y + x - px)
            px = x
            out.append(y)
        return out

    def lp(xs, fc):
        rc = 1.0 / (2.0 * math.pi * fc)
        a = (1.0 / sr) / (rc + 1.0 / sr)
        out, y = [], 0.0
        for x in xs:
            y = y + a * (x - y)
            out.append(y)
        return out

    sig = lp(hp(mono, 320.0), 2900.0)

    # Gentle soft-clipping + hollow metallic delay taps + faint static hiss
    rng = random.Random(42)
    d1, d2 = int(sr * 0.047), int(sr * 0.113)
    out = []
    for i, x in enumerate(sig):
        x = math.tanh(x * 2.2) * 0.72
        e1 = out[i - d1] * 0.24 if i >= d1 else 0.0
        e2 = out[i - d2] * 0.14 if i >= d2 else 0.0
        hiss = rng.uniform(-1.0, 1.0) * 0.012
        crackle = rng.uniform(-0.18, 0.18) if rng.random() < 0.00045 else 0.0
        out.append(x + e1 + e2 + hiss + crackle)

    peak = max(abs(v) for v in out) or 1.0
    scale = 0.88 / peak
    Path(dst_path).parent.mkdir(parents=True, exist_ok=True)
    with wave.open(dst_path, "wb") as wf:
        wf.setnchannels(1)
        wf.setsampwidth(2)
        wf.setframerate(sr)
        frames = bytearray()
        for v in out:
            frames.extend(struct.pack("<h", max(-32767, min(32767, int(v * scale * 32767)))))
        wf.writeframes(bytes(frames))
    print(f"Saved radio-filtered beacon WAV: {dst_path}")

if __name__ == "__main__":
    if len(sys.argv) < 3:
        print("Usage: python3 tools/filter_beacon_audio.py <input.wav> <output.wav>")
        sys.exit(1)
    filter_beacon_wav(sys.argv[1], sys.argv[2])
