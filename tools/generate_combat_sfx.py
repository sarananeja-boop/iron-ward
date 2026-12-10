#!/usr/bin/env python3
"""Deterministic DSP synthesis of 8 layered dark-frontier combat SFX WAVs (44100 Hz, 16-bit mono)."""

import math
import os
import random
import struct
import wave

SR = 44100
OUT_DIR = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "assets", "audio", "combat")


def write_wav(filename: str, samples: list[float]) -> str:
    os.makedirs(OUT_DIR, exist_ok=True)
    peak = max((abs(s) for s in samples), default=1.0)
    scale = 0.92 / max(peak, 1e-6)
    path = os.path.join(OUT_DIR, filename)
    with wave.open(path, "wb") as wf:
        wf.setnchannels(1)
        wf.setsampwidth(2)
        wf.setframerate(SR)
        packed = bytearray(len(samples) * 2)
        for i, s in enumerate(samples):
            v = max(-1.0, min(1.0, math.tanh(s * scale * 1.15)))
            struct.pack_into("<h", packed, i * 2, int(v * 32767.0))
        wf.writeframes(bytes(packed))
    return path


def lowpass(samples: list[float], cutoff_hz: float) -> list[float]:
    rc = 1.0 / (2.0 * math.pi * max(cutoff_hz, 20.0))
    dt = 1.0 / SR
    alpha = dt / (rc + dt)
    out = [0.0] * len(samples)
    y = 0.0
    for i, x in enumerate(samples):
        y += alpha * (x - y)
        out[i] = y
    return out


def highpass(samples: list[float], cutoff_hz: float) -> list[float]:
    lp = lowpass(samples, cutoff_hz)
    return [samples[i] - lp[i] for i in range(len(samples))]


def gen_blade_clash_ring() -> list[float]:
    dur = 0.85
    n = int(SR * dur)
    rng = random.Random(101)
    noise = [rng.uniform(-1.0, 1.0) for _ in range(n)]
    sparks = highpass(noise, 3400.0)
    impact_noise = lowpass(noise, 1800.0)
    partials = [
        (1180.0, 1.00, 5.2),
        (1760.0, 0.78, 6.4),
        (2420.0, 0.62, 7.8),
        (3190.0, 0.48, 9.5),
        (4680.0, 0.30, 13.0),
    ]
    out = [0.0] * n
    sub_phase = 0.0
    for i in range(n):
        t = i / SR
        # Sharp anvil steel strike transient
        transient = impact_noise[i] * math.exp(-t * 58.0) * 1.45
        # FM inharmonic forged-steel bell ring
        fm_mod = math.sin(2.0 * math.pi * 620.0 * t) * 2.4 * math.exp(-t * 18.0)
        bell = 0.0
        for freq, amp, decay in partials:
            bell += math.sin(2.0 * math.pi * freq * t + fm_mod) * amp * math.exp(-t * decay)
        # Sub-bass air shockwave 55 -> 28 Hz
        f_sub = 28.0 + 27.0 * math.exp(-t * 14.0)
        sub_phase += 2.0 * math.pi * f_sub / SR
        sub = math.sin(sub_phase) * math.exp(-t * 8.5) * 0.95
        # Hot spark sizzle
        sizzle = sparks[i] * math.exp(-t * 10.5) * (0.45 + 0.55 * abs(math.sin(2.0 * math.pi * 24.0 * t))) * 0.42
        out[i] = transient + bell * 0.52 + sub + sizzle
    return out


def gen_blade_lock_grind() -> list[float]:
    dur = 1.15
    n = int(SR * dur)
    rng = random.Random(202)
    noise = [rng.uniform(-1.0, 1.0) for _ in range(n)]
    hp = highpass(noise, 2400.0)
    bp = lowpass(hp, 6200.0)
    out = [0.0] * n
    p1 = p2 = 0.0
    for i in range(n):
        t = i / SR
        env = min(1.0, t / 0.05) * min(1.0, (dur - t) / 0.14)
        # Tension metallic grinding screech
        f1 = 840.0 + 220.0 * math.sin(2.0 * math.pi * 3.1 * t) + 60.0 * math.sin(2.0 * math.pi * 17.0 * t)
        f2 = 1690.0 + 340.0 * math.sin(2.0 * math.pi * 4.7 * t + 1.1)
        p1 += 2.0 * math.pi * f1 / SR
        p2 += 2.0 * math.pi * f2 / SR
        grind = (math.sin(p1) * 0.48 + math.sin(p2) * 0.34) * (0.65 + 0.35 * math.sin(2.0 * math.pi * 31.0 * t))
        # Bio-electric crackle pulses
        crackle_gate = 1.0 if (math.sin(2.0 * math.pi * 19.0 * t) + math.sin(2.0 * math.pi * 43.0 * t)) > 1.1 else 0.18
        crackle = bp[i] * (0.55 + 0.95 * crackle_gate)
        # Low tension hum
        hum = math.sin(2.0 * math.pi * (72.0 + 18.0 * t) * t) * 0.38
        out[i] = (grind * 0.52 + crackle * 0.62 + hum) * env
    return out


def gen_perilous_kanji_sting() -> list[float]:
    dur = 0.58
    n = int(SR * dur)
    rng = random.Random(303)
    noise = highpass([rng.uniform(-1.0, 1.0) for _ in range(n)], 2200.0)
    out = [0.0] * n
    sub_p = 0.0
    for i in range(n):
        t = i / SR
        # Piercing Sekiro-inspired brass/steel warning chime
        attack = min(1.0, t / 0.008)
        chime_env = attack * math.exp(-t * 5.2)
        trem = 0.85 + 0.15 * math.sin(2.0 * math.pi * 28.0 * t)
        chime = (
            math.sin(2.0 * math.pi * 740.0 * t) * 0.70
            + math.sin(2.0 * math.pi * 1108.7 * t) * 0.58
            + math.sin(2.0 * math.pi * 1480.0 * t) * 0.52
            + math.sin(2.0 * math.pi * 2217.5 * t) * 0.36
            + math.sin(2.0 * math.pi * 2960.0 * t) * 0.22
        ) * chime_env * trem
        # Ominous sub-drop 95 -> 42 Hz
        f_sub = 42.0 + 53.0 * math.exp(-t * 9.0)
        sub_p += 2.0 * math.pi * f_sub / SR
        sub = math.sin(sub_p) * math.exp(-t * 4.8) * 0.85
        # Sharp metallic scrape onset
        scrape = noise[i] * math.exp(-t * 28.0) * 0.45
        out[i] = chime * 0.62 + sub + scrape
    return out


def gen_posture_shatter_gong() -> list[float]:
    dur = 0.95
    n = int(SR * dur)
    rng = random.Random(404)
    noise = [rng.uniform(-1.0, 1.0) for _ in range(n)]
    shatter_hp = highpass(noise, 3000.0)
    drum_lp = lowpass(noise, 500.0)
    out = [0.0] * n
    drum_p = 0.0
    gong_partials = [(210.0, 0.85, 3.2), (318.0, 0.72, 3.8), (476.0, 0.58, 4.5), (712.0, 0.45, 5.8), (1140.0, 0.30, 7.2)]
    for i in range(n):
        t = i / SR
        f_drum = 34.0 + 44.0 * math.exp(-t * 16.0)
        drum_p += 2.0 * math.pi * f_drum / SR
        drum = math.sin(drum_p) * math.exp(-t * 4.4) * 1.15 + drum_lp[i] * math.exp(-t * 26.0) * 0.85
        fm = math.sin(2.0 * math.pi * 155.0 * t) * 1.9 * math.exp(-t * 5.0)
        gong = 0.0
        for freq, amp, dec in gong_partials:
            gong += math.sin(2.0 * math.pi * freq * t + fm) * amp * math.exp(-t * dec)
        shatter = shatter_hp[i] * math.exp(-t * 14.0) * 0.55
        out[i] = drum + gong * 0.45 + shatter
    return out


def gen_critical_visceral_stab() -> list[float]:
    dur = 0.72
    n = int(SR * dur)
    rng = random.Random(505)
    noise = [rng.uniform(-1.0, 1.0) for _ in range(n)]
    crunch = highpass(lowpass(noise, 3200.0), 420.0)
    out = [0.0] * n
    sub_p = 0.0
    for i in range(n):
        t = i / SR
        # Deep 48 Hz visceral boom
        f_sub = 32.0 + 38.0 * math.exp(-t * 13.0)
        sub_p += 2.0 * math.pi * f_sub / SR
        sub = math.sin(sub_p) * math.exp(-t * 5.6) * 1.25
        # Armor / bone crunch double impulse (entry + rupture)
        imp1 = crunch[i] * math.exp(-t * 32.0) * 1.2
        imp2 = crunch[i] * math.exp(-max(0.0, t - 0.11) * 20.0) * (1.0 if t >= 0.11 else 0.0) * 0.9
        # Bio-energy metallic resonance ring
        ring = (math.sin(2.0 * math.pi * 380.0 * t) * 0.45 + math.sin(2.0 * math.pi * 920.0 * t) * 0.25) * math.exp(-t * 8.0)
        out[i] = sub + imp1 + imp2 + ring
    return out


def gen_bio_crescent_wave() -> list[float]:
    dur = 0.62
    n = int(SR * dur)
    rng = random.Random(606)
    noise = [rng.uniform(-1.0, 1.0) for _ in range(n)]
    whoosh_lp = lowpass(noise, 2600.0)
    whoosh_hp = highpass(whoosh_lp, 320.0)
    out = [0.0] * n
    phase = 0.0
    for i in range(n):
        t = i / SR
        env = math.sin(math.pi * min(1.0, t / dur)) ** 0.75 * math.exp(-t * 2.2)
        freq = 280.0 + 580.0 * math.sin(math.pi * min(1.0, t / 0.35))
        phase += 2.0 * math.pi * freq / SR
        plasma = (math.sin(phase) * 0.55 + math.sin(phase * 1.503) * 0.32 + math.sin(phase * 2.01) * 0.18)
        sub = math.sin(2.0 * math.pi * (88.0 - 38.0 * (t / dur)) * t) * 0.42
        out[i] = (plasma * 0.55 + whoosh_hp[i] * 0.85 + sub) * env
    return out


def gen_bone_earth_eruption() -> list[float]:
    dur = 0.78
    n = int(SR * dur)
    rng = random.Random(707)
    noise = [rng.uniform(-1.0, 1.0) for _ in range(n)]
    rumble = lowpass(noise, 240.0)
    cracks = highpass(lowpass(noise, 4200.0), 750.0)
    out = [0.0] * n
    sub_p = 0.0
    burst_times = [0.0, 0.06, 0.14, 0.24]
    for i in range(n):
        t = i / SR
        f_sub = 30.0 + 42.0 * math.exp(-t * 10.0)
        sub_p += 2.0 * math.pi * f_sub / SR
        sub = math.sin(sub_p) * math.exp(-t * 4.8) * 1.1
        rumb = rumble[i] * math.exp(-t * 3.8) * 1.4
        crack_env = 0.0
        for bt in burst_times:
            if t >= bt:
                crack_env += math.exp(-(t - bt) * 38.0)
        shard = cracks[i] * crack_env * 0.78
        out[i] = sub + rumb + shard
    return out


def gen_mikiri_stomp_boom() -> list[float]:
    dur = 0.66
    n = int(SR * dur)
    rng = random.Random(808)
    noise = [rng.uniform(-1.0, 1.0) for _ in range(n)]
    metal_snap = highpass(noise, 1800.0)
    out = [0.0] * n
    sub_p = 0.0
    for i in range(n):
        t = i / SR
        f_sub = 36.0 + 62.0 * math.exp(-t * 22.0)
        sub_p += 2.0 * math.pi * f_sub / SR
        stomp = math.sin(sub_p) * math.exp(-t * 7.2) * 1.3
        # Crisp boot-on-steel clamp ring
        clamp = (
            math.sin(2.0 * math.pi * 960.0 * t) * 0.65
            + math.sin(2.0 * math.pi * 1540.0 * t) * 0.50
            + math.sin(2.0 * math.pi * 2380.0 * t) * 0.35
        ) * math.exp(-t * 11.0)
        snap = metal_snap[i] * math.exp(-t * 48.0) * 1.05
        out[i] = stomp + clamp * 0.58 + snap
    return out


def main() -> None:
    generators = {
        "blade_clash_ring.wav": gen_blade_clash_ring,
        "blade_lock_grind.wav": gen_blade_lock_grind,
        "perilous_kanji_sting.wav": gen_perilous_kanji_sting,
        "posture_shatter_gong.wav": gen_posture_shatter_gong,
        "critical_visceral_stab.wav": gen_critical_visceral_stab,
        "bio_crescent_wave.wav": gen_bio_crescent_wave,
        "bone_earth_eruption.wav": gen_bone_earth_eruption,
        "mikiri_stomp_boom.wav": gen_mikiri_stomp_boom,
    }
    for name, fn in generators.items():
        path = write_wav(name, fn())
        size = os.path.getsize(path)
        print(f"Generated {name:28s} ({size:7d} bytes)")


if __name__ == "__main__":
    main()
