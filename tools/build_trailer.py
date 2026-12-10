#!/usr/bin/env python3
"""
Studio Trailer Post-Production & Multi-Track Audio Mastering Pipeline
for Cosmic Hybrid RPG (Godot 4.7.2 in-engine 3D footage -> 1080p H.264 MP4).
"""
import math
import os
import subprocess
import wave
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont
import imageio_ffmpeg

FFMPEG = imageio_ffmpeg.get_ffmpeg_exe()
AUDIO_ROOT = Path("/Users/SMILE/cosmic-hybrid-rpg/assets/audio")
RAW_DIR = Path("/Users/SMILE/.gemini/antigravity/brain/e589124a-8c81-4d1a-b6c3-72aa08b92990/scratch/trailer_raw")
WORK_DIR = Path("/Users/SMILE/.gemini/antigravity/brain/e589124a-8c81-4d1a-b6c3-72aa08b92990/scratch/trailer_work")
OUT_MP4 = Path("/Users/SMILE/cosmic-hybrid-rpg/Iron_Ward_Teaser_Trailer_1080p.mp4")

SR = 48000


def load_wav_stereo(path: Path, target_sr: int = SR) -> np.ndarray:
    """Loads a WAV file as float32 stereo (N, 2) resampled to target_sr."""
    with wave.open(str(path), "rb") as w:
        sr = w.getframerate()
        ch = w.getnchannels()
        sw = w.getsampwidth()
        raw = w.readframes(w.getnframes())
    if sw == 2:
        arr = np.frombuffer(raw, dtype=np.int16).astype(np.float32) / 32768.0
    elif sw == 4:
        arr = np.frombuffer(raw, dtype=np.int32).astype(np.float32) / 2147483648.0
    else:
        raise ValueError(f"Unsupported sample width {sw} in {path}")
    if ch == 1:
        arr = np.stack([arr, arr], axis=-1)
    else:
        arr = arr.reshape(-1, ch)[:, :2]
    if sr != target_sr:
        new_n = int(round(len(arr) * (target_sr / float(sr))))
        x_old = np.linspace(0.0, 1.0, len(arr), dtype=np.float64)
        x_new = np.linspace(0.0, 1.0, new_n, dtype=np.float64)
        out = np.empty((new_n, 2), dtype=np.float32)
        out[:, 0] = np.interp(x_new, x_old, arr[:, 0])
        out[:, 1] = np.interp(x_new, x_old, arr[:, 1])
        arr = out
    return arr


def slice_audio(arr: np.ndarray, t0: float, t1: float, fade_in: float = 0.04, fade_out: float = 0.08) -> np.ndarray:
    i0 = max(0, int(round(t0 * SR)))
    i1 = min(len(arr), int(round(t1 * SR)))
    seg = arr[i0:i1].copy()
    if len(seg) == 0:
        return seg
    fi = min(len(seg), int(round(fade_in * SR)))
    fo = min(len(seg), int(round(fade_out * SR)))
    if fi > 1:
        seg[:fi] *= np.linspace(0.0, 1.0, fi, dtype=np.float32)[:, None]
    if fo > 1:
        seg[-fo:] *= np.linspace(1.0, 0.0, fo, dtype=np.float32)[:, None]
    return seg


def add_to_mix(mix: np.ndarray, seg: np.ndarray, start_s: float, gain_db: float = 0.0, pan: float = 0.0):
    gain = 10.0 ** (gain_db / 20.0)
    i0 = int(round(start_s * SR))
    if i0 >= len(mix) or len(seg) == 0:
        return
    i1 = min(len(mix), i0 + len(seg))
    n = i1 - i0
    if n <= 0:
        return
    l_g = gain * math.cos((pan + 1.0) * math.pi * 0.25) * math.sqrt(2.0)
    r_g = gain * math.sin((pan + 1.0) * math.pi * 0.25) * math.sqrt(2.0)
    mix[i0:i1, 0] += seg[:n, 0] * l_g
    mix[i0:i1, 1] += seg[:n, 1] * r_g


def build_master_audio(out_wav: Path, total_s: float = 37.5):
    print("Mastering 48kHz stereo trailer audio...")
    N = int(round(total_s * SR))
    music_bus = np.zeros((N, 2), dtype=np.float32)
    vo_bus = np.zeros((N, 2), dtype=np.float32)
    sfx_bus = np.zeros((N, 2), dtype=np.float32)

    # 1. MUSIC BED
    valen_mus = load_wav_stereo(AUDIO_ROOT / "music/act0_valen_sunlit_ambient.wav")
    eclipse_mus = load_wav_stereo(AUDIO_ROOT / "music/cutscene_eclipse_score.wav")

    # Warm sunlit Act 0 score (0.0 -> 7.85s)
    add_to_mix(music_bus, slice_audio(valen_mus, 6.0, 14.0, fade_in=0.6, fade_out=0.35), 0.0, gain_db=-4.5)

    # Epic Eclipse score starting at 7.75s cued at 24.5s so the silent breath hits ~18.25s and
    # the FULL ORCHESTRAL CLIMAX (36.0s) explodes right on Marshal Varn's reveal & combat montage (19.25s)!
    add_to_mix(music_bus, slice_audio(eclipse_mus, 24.5, 53.8, fade_in=0.35, fade_out=2.6), 7.75, gain_db=-2.8)

    # 2. REAL VOICEOVER CAST (normalized & crystal-clear)
    def prep_vo(rel: str, t0: float, t1: float, target_peak: float = 0.85):
        a = slice_audio(load_wav_stereo(AUDIO_ROOT / rel), t0, t1, fade_in=0.03, fade_out=0.10)
        pk = float(np.max(np.abs(a))) + 1e-6
        return a * (target_peak / pk)

    # Act 0 Orrik sparring line (0.2s -> 7.6s)
    vo_orrik_spar = prep_vo("dialogue/orrik_spar_start.wav", 0.0, 7.55, 0.86)
    add_to_mix(vo_bus, vo_orrik_spar, 0.15, gain_db=0.5)

    # Act 2 Orrik Eclipse sacrifice line across Viaduct reveal & Kael weapon showcase (10.1s -> 16.9s)
    vo_orrik_ecl = prep_vo("dialogue/mentor_orrik_eclipse.wav", 0.35, 7.15, 0.88)
    add_to_mix(vo_bus, vo_orrik_ecl, 10.1, gain_db=0.8)

    # Act 3 Marshal Varn deep helmeted boss intro across Boss reveal & duel standoff (17.7s -> 24.6s)
    vo_varn = prep_vo("bosses/boss_varn_intro.wav", 0.0, 6.95, 0.88)
    add_to_mix(vo_bus, vo_varn, 17.7, gain_db=1.2)

    # 3. FRAME-ACCURATE COMBAT & CINEMATIC SFX
    def load_sfx(rel: str):
        a = load_wav_stereo(AUDIO_ROOT / rel)
        pk = float(np.max(np.abs(a))) + 1e-6
        return a * (0.90 / pk)

    sfx_l_def = load_sfx("weapons/light_steel_deflect_01.wav")
    sfx_h_def = load_sfx("weapons/heavy_cleaver_deflect_01.wav")
    sfx_h_imp = load_sfx("weapons/heavy_cleaver_impact_01.wav")
    sfx_l_imp = load_sfx("weapons/light_steel_impact_01.wav")
    sfx_h_sw = load_sfx("weapons/heavy_cleaver_swing_01.wav")
    sfx_pike = load_sfx("weapons/pike_thrust_01.wav")
    sfx_dodge = load_sfx("dodge_whoosh.wav")
    sfx_step = load_sfx("boss_footstep.wav")
    sfx_awake = load_sfx("awakening_surge.wav")

    # Act 0 sparring clashes (4.95s, 5.65s)
    add_to_mix(sfx_bus, sfx_l_def, 4.92, gain_db=-2.0, pan=0.1)
    add_to_mix(sfx_bus, sfx_l_def, 5.62, gain_db=-3.0, pan=-0.1)

    # Hard cut to black on "THEN THE SKY BROKE." (7.78s)
    add_to_mix(sfx_bus, sfx_h_def, 7.75, gain_db=0.5)
    add_to_mix(sfx_bus, sfx_awake, 7.82, gain_db=-4.0)

    # Planet 1 starts at 9.8s -> Kael weapon swaps at 15.35s (Cleaver) & 16.45s (Vein-Pike)
    add_to_mix(sfx_bus, sfx_l_def, 15.32, gain_db=-6.5, pan=0.15)
    add_to_mix(sfx_bus, sfx_pike, 16.45, gain_db=-3.0, pan=-0.1)

    # Marshal Varn heavy footsteps emerging from mist (18.3s, 19.4s, 20.5s)
    for ft in (18.3, 19.4, 20.5):
        add_to_mix(sfx_bus, sfx_step, ft, gain_db=-3.0)

    # Shot 7: Varn cleave + Kael quickstep roll + counter-slash (24.6 -> 27.2s)
    add_to_mix(sfx_bus, sfx_h_sw, 24.85, gain_db=-1.5, pan=-0.2)
    add_to_mix(sfx_bus, sfx_dodge, 25.05, gain_db=-1.0, pan=0.2)
    add_to_mix(sfx_bus, sfx_l_imp, 25.80, gain_db=-0.5)
    add_to_mix(sfx_bus, sfx_l_def, 25.82, gain_db=-3.0)

    # Shot 8: Close-up golden deflect spark shower + counter hit (27.2 -> 29.6s)
    add_to_mix(sfx_bus, sfx_h_def, 27.70, gain_db=1.0)
    add_to_mix(sfx_bus, sfx_l_def, 27.73, gain_db=-1.0, pan=0.2)
    add_to_mix(sfx_bus, sfx_h_imp, 28.45, gain_db=0.0, pan=-0.1)

    # Shot 9: Phase 2 crimson shockwave + final smash cut impact (29.6 -> 32.3s)
    add_to_mix(sfx_bus, sfx_awake, 29.62, gain_db=-1.5)
    add_to_mix(sfx_bus, sfx_h_sw, 31.15, gain_db=-0.5)
    add_to_mix(sfx_bus, sfx_h_imp, 31.55, gain_db=1.5)
    add_to_mix(sfx_bus, sfx_h_def, 31.57, gain_db=1.0)

    # Auto-duck music smoothly whenever dialogue is active so VO stays crisp & intelligible
    vo_env = np.max(np.abs(vo_bus), axis=1)
    win = int(SR * 0.25)
    kernel = np.ones(win, dtype=np.float32) / float(win)
    smooth_env = np.convolve(vo_env, kernel, mode="same")
    duck = 1.0 - np.clip(smooth_env * 4.5, 0.0, 0.56)
    music_bus *= duck[:, None]

    # Sum + soft cinema limiter (tanh) + final fade-out
    master = music_bus + vo_bus + sfx_bus
    # Crisp silence punch right after final smash cut (32.25 -> 32.60) while letting metallic ring breathe
    master = np.tanh(master * 0.92) * 0.95
    fo = int(SR * 1.4)
    master[-fo:] *= np.linspace(1.0, 0.0, fo, dtype=np.float32)[:, None]

    pcm = np.clip(master * 32767.0, -32768, 32767).astype(np.int16)
    out_wav.parent.mkdir(parents=True, exist_ok=True)
    with wave.open(str(out_wav), "wb") as w:
        w.setnchannels(2)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(pcm.tobytes())
    print(f"Saved mastered audio: {out_wav} ({total_s:.1f}s)")


def load_font(candidates, size):
    for p in candidates:
        if os.path.exists(p):
            try:
                return ImageFont.truetype(p, size)
            except Exception:
                pass
    return ImageFont.load_default()


def draw_tracked_centered(draw, y, text, font, fill, tracking=8, W=1920):
    widths = [draw.textbbox((0, 0), ch, font=font)[2] for ch in text]
    total_w = sum(widths) + tracking * max(0, len(text) - 1)
    x = (W - total_w) * 0.5
    for ch, cw in zip(text, widths):
        draw.text((x, y), ch, font=font, fill=fill)
        x += cw + tracking


def render_title_card(out_png: Path, main_text: str, sub1: str = "", sub2: str = "", show_rule: bool = False):
    W, H = 1920, 1080
    # Rich dark charcoal-obsidian background with subtle warm ember radial glow at center
    yy, xx = np.mgrid[0:H, 0:W].astype(np.float32)
    nx = (xx - W * 0.5) / (W * 0.5)
    ny = (yy - H * 0.5) / (H * 0.5)
    r2 = nx * nx * 0.65 + ny * ny
    glow = np.exp(-r2 * 2.8)
    bg = np.zeros((H, W, 3), dtype=np.float32)
    bg[:, :, 0] = 6.0 + glow * 26.0
    bg[:, :, 1] = 6.0 + glow * 16.0
    bg[:, :, 2] = 9.0 + glow * 14.0
    # Subtle fine film grain
    rng = np.random.default_rng(42)
    bg += rng.normal(0, 1.4, bg.shape)
    base = Image.fromarray(np.clip(bg, 0, 255).astype(np.uint8), mode="RGB")

    serif_paths = [
        "/System/Library/Fonts/Supplemental/Didot.ttc",
        "/System/Library/Fonts/Palatino.ttc",
        "/System/Library/Fonts/Supplemental/Baskerville.ttc",
        "/System/Library/Fonts/Supplemental/Georgia.ttf",
    ]
    sans_paths = [
        "/System/Library/Fonts/Optima.ttc",
        "/System/Library/Fonts/Avenir Next.ttc",
        "/System/Library/Fonts/Supplemental/Futura.ttc",
    ]

    # Soft amber glow layer behind main title
    glow_layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow_layer)
    f_main = load_font(serif_paths, 118 if show_rule else 72)
    main_y = 370 if show_rule else 495
    draw_tracked_centered(gd, main_y, main_text, f_main, (220, 165, 95, 165), tracking=22 if show_rule else 16, W=W)
    glow_layer = glow_layer.filter(ImageFilter.GaussianBlur(14))

    comp = Image.alpha_composite(base.convert("RGBA"), glow_layer)
    draw = ImageDraw.Draw(comp)
    draw_tracked_centered(draw, main_y, main_text, f_main, (238, 228, 206, 255), tracking=22 if show_rule else 16, W=W)

    if show_rule:
        # Thin antique-gold divider rule
        draw.line([(W // 2 - 260, 528), (W // 2 + 260, 528)], fill=(192, 154, 92, 210), width=2)
    if sub1:
        f_sub1 = load_font(sans_paths, 30)
        draw_tracked_centered(draw, 560, sub1, f_sub1, (206, 198, 184, 240), tracking=12, W=W)
    if sub2:
        f_sub2 = load_font(sans_paths, 24)
        draw_tracked_centered(draw, 635, sub2, f_sub2, (168, 152, 128, 220), tracking=9, W=W)

    # Subtle 2.35:1 cinema letterbox bars
    draw.rectangle([0, 0, W, 130], fill=(0, 0, 0, 255))
    draw.rectangle([0, H - 130, W, H], fill=(0, 0, 0, 255))

    out_png.parent.mkdir(parents=True, exist_ok=True)
    comp.convert("RGB").save(out_png)
    print(f"Rendered title card: {out_png}")


def run(cmd):
    print("RUN:", " ".join(cmd[:8]), "...")
    subprocess.run(cmd, check=True)


def main():
    WORK_DIR.mkdir(parents=True, exist_ok=True)
    reel1 = RAW_DIR / "reel1_act0.avi"
    reel2 = RAW_DIR / "reel2_planet1.avi"
    assert reel1.exists(), f"Missing {reel1}"
    assert reel2.exists(), f"Missing {reel2}"

    # 1. Master 48kHz stereo audio (37.5s)
    master_wav = WORK_DIR / "master_audio.wav"
    build_master_audio(master_wav, total_s=37.5)

    # 2. Render crisp 1080p serif title cards
    card_turn = WORK_DIR / "card_turn.png"
    card_end = WORK_DIR / "card_end.png"
    render_title_card(card_turn, "THEN THE SKY BROKE.", show_rule=False)
    render_title_card(
        card_end,
        "IRON WARD",
        sub1="A 3D DARK SCI-FI ACTION RPG",
        sub2="IN DEVELOPMENT  ·  GODOT 4.7  ·  COMING SOON",
        show_rule=True,
    )

    # 3. Assemble 1920x1080 @ 30fps H.264 MP4 with 2.35:1 letterbox, subtle filmic grade & fades
    # Segments:
    #   [0] reel1_act0.avi: 0.0 -> 7.8s (fade in 0.6s)
    #   [1] card_turn.png:  2.0s (7.8 -> 9.8s, subtle fade in/out)
    #   [2] reel2_planet1.avi: 0.0 -> 22.5s (9.8 -> 32.3s, fade in 0.25s, smash-cut end!)
    #   [3] card_end.png:   5.2s (32.3 -> 37.5s, fade in 0.65s, fade out 1.1s)
    cinema_vf_day = (
        "scale=1920:1080:flags=lanczos,"
        "eq=contrast=1.05:saturation=1.04:brightness=0.0,"
        "vignette=angle=PI/5.5,"
        "drawbox=x=0:y=0:w=iw:h=130:color=black@1.0:t=fill,"
        "drawbox=x=0:y=ih-130:w=iw:h=130:color=black@1.0:t=fill"
    )
    cinema_vf_dark = (
        "scale=1920:1080:flags=lanczos,"
        "eq=contrast=1.07:saturation=1.06:brightness=0.028:gamma=1.10,"
        "vignette=angle=PI/5.2,"
        "drawbox=x=0:y=0:w=iw:h=130:color=black@1.0:t=fill,"
        "drawbox=x=0:y=ih-130:w=iw:h=130:color=black@1.0:t=fill"
    )

    fc = (
        f"[0:v]trim=0:7.8,setpts=PTS-STARTPTS,fps=30,{cinema_vf_day},"
        f"fade=t=in:st=0:d=0.65[v0];"
        f"[1:v]fps=30,scale=1920:1080,trim=0:2.0,setpts=PTS-STARTPTS,"
        f"fade=t=in:st=0:d=0.22,fade=t=out:st=1.65:d=0.35[v1];"
        f"[2:v]trim=0:22.5,setpts=PTS-STARTPTS,fps=30,{cinema_vf_dark},"
        f"fade=t=in:st=0:d=0.25[v2];"
        f"[3:v]fps=30,scale=1920:1080,trim=0:5.2,setpts=PTS-STARTPTS,"
        f"fade=t=in:st=0:d=0.65,fade=t=out:st=4.0:d=1.2[v3];"
        f"[v0][v1][v2][v3]concat=n=4:v=1:a=0,format=yuv420p[vout]"
    )

    cmd = [
        FFMPEG, "-y",
        "-i", str(reel1),
        "-loop", "1", "-t", "2.0", "-i", str(card_turn),
        "-i", str(reel2),
        "-loop", "1", "-t", "5.2", "-i", str(card_end),
        "-i", str(master_wav),
        "-filter_complex", fc,
        "-map", "[vout]",
        "-map", "4:a",
        "-c:v", "libx264", "-preset", "medium", "-crf", "17",
        "-pix_fmt", "yuv420p",
        "-c:a", "aac", "-b:a", "256k", "-ar", "48000",
        "-movflags", "+faststart",
        "-shortest",
        str(OUT_MP4),
    ]
    run(cmd)
    print(f"\nDONE! Epic 1080p Teaser Trailer saved to: {OUT_MP4} ({OUT_MP4.stat().st_size:,} bytes)")


if __name__ == "__main__":
    main()
