#!/usr/bin/env python3
"""Generate JAMMED!'s original soundtrack and SFX from scratch.

Everything is synthesized with numpy: no samples, no third-party audio.
Music is rendered to OGG Vorbis loops; SFX to mono/stereo WAV files.
"""
from __future__ import annotations

import math
import subprocess
import wave
from pathlib import Path

import numpy as np

SR = 44100
OUT = Path(__file__).resolve().parent.parent / "assets" / "audio"
OUT.mkdir(parents=True, exist_ok=True)
rng = np.random.default_rng(7)


def midi(n: float) -> float:
    return 440.0 * (2.0 ** ((n - 69.0) / 12.0))


def env(n: int, a: float, d: float, s: float, r: float) -> np.ndarray:
    a_n = max(1, int(a * SR))
    d_n = max(1, int(d * SR))
    r_n = max(1, int(r * SR))
    out = np.zeros(n, dtype=np.float64)
    attack = min(a_n, n)
    out[:attack] = np.linspace(0.0, 1.0, attack, endpoint=False)
    decay_end = min(n, attack + d_n)
    if decay_end > attack:
        out[attack:decay_end] = np.linspace(1.0, s, decay_end - attack, endpoint=False)
    sustain_end = max(decay_end, n - r_n)
    out[decay_end:sustain_end] = s
    release = n - sustain_end
    if release > 0:
        out[sustain_end:] = np.linspace(s, 0.0, release, endpoint=False)
    return out


def lowpass(x: np.ndarray, cutoff: float) -> np.ndarray:
    # FFT-domain one-pole response: vectorized and clean enough for SFX.
    n = x.size
    spec = np.fft.rfft(x)
    freqs = np.fft.rfftfreq(n, 1.0 / SR)
    spec *= 1.0 / (1.0 + (freqs / max(1.0, cutoff)) ** 2)
    return np.fft.irfft(spec, n)


def highpass(x: np.ndarray, cutoff: float) -> np.ndarray:
    n = x.size
    spec = np.fft.rfft(x)
    freqs = np.fft.rfftfreq(n, 1.0 / SR)
    ratio = (freqs / max(1.0, cutoff)) ** 2
    spec *= ratio / (1.0 + ratio)
    return np.fft.irfft(spec, n)


def wave_shape(phase: np.ndarray, kind: str) -> np.ndarray:
    if kind == "sine":
        return np.sin(phase)
    if kind == "saw":
        return 2.0 * (phase / (2.0 * math.pi) % 1.0) - 1.0
    if kind == "square":
        return np.sign(np.sin(phase))
    if kind == "tri":
        return 2.0 * np.abs(2.0 * (phase / (2.0 * math.pi) % 1.0) - 1.0) - 1.0
    return np.sin(phase)


def tone(freq: float, dur: float, amp: float, kind: str = "sine", a: float = 0.01,
         d: float = 0.1, s: float = 0.6, r: float = 0.1, vibrato: float = 0.0,
         cutoff: float = 0.0, detune: float = 0.0) -> np.ndarray:
    n = int(dur * SR)
    t = np.arange(n) / SR
    mod = 1.0 + vibrato * np.sin(2.0 * math.pi * 5.2 * t)
    phase = 2.0 * math.pi * freq * mod * t
    sig = wave_shape(phase, kind)
    if detune:
        sig = 0.5 * (sig + wave_shape(phase * (1.0 + detune), kind))
    if cutoff > 0:
        sig = lowpass(sig, cutoff)
    return sig * env(n, a, d, s, r) * amp


def add(buf: np.ndarray, start: float, mono: np.ndarray, pan: float = 0.0) -> None:
    i0 = int(start * SR)
    if i0 >= buf.shape[0]:
        return
    i1 = min(buf.shape[0], i0 + mono.size)
    chunk = mono[: i1 - i0]
    buf[i0:i1, 0] += chunk * (1.0 - max(0.0, pan))
    buf[i0:i1, 1] += chunk * (1.0 + min(0.0, pan))


def kick(dur: float = 0.32, amp: float = 0.5) -> np.ndarray:
    n = int(dur * SR)
    t = np.arange(n) / SR
    freq = 45.0 + 120.0 * np.exp(-t * 28.0)
    phase = 2.0 * math.pi * np.cumsum(freq) / SR
    return np.sin(phase) * np.exp(-t * 11.0) * amp


def snare(dur: float = 0.22, amp: float = 0.25) -> np.ndarray:
    n = int(dur * SR)
    t = np.arange(n) / SR
    noise = rng.normal(0.0, 1.0, n)
    noise = highpass(noise, 900.0)
    body = np.sin(2.0 * math.pi * 185.0 * t) * 0.4
    return (noise * 0.8 + body) * np.exp(-t * 18.0) * amp


def hat(dur: float = 0.07, amp: float = 0.12) -> np.ndarray:
    n = int(dur * SR)
    t = np.arange(n) / SR
    noise = rng.normal(0.0, 1.0, n)
    noise = highpass(noise, 6000.0)
    return noise * np.exp(-t * 55.0) * amp


def clap(dur: float = 0.18, amp: float = 0.2) -> np.ndarray:
    n = int(dur * SR)
    t = np.arange(n) / SR
    noise = highpass(rng.normal(0.0, 1.0, n), 1200.0)
    gate = (np.sin(2.0 * math.pi * 30.0 * t) > -0.2).astype(float)
    return noise * gate * np.exp(-t * 20.0) * amp


def render_music(name: str, bpm: float, bars: int, title: bool) -> None:
    beat = 60.0 / bpm
    bar = beat * 4.0
    total = bars * bar
    n = int(total * SR)
    buf = np.zeros((n, 2), dtype=np.float64)
    # A minor / F / C / G, one chord per bar, repeated.
    roots = [45, 41, 48, 43]  # A2, F2, C3, G2
    chords = [
        [57, 60, 64],  # A minor
        [53, 57, 60],  # F major
        [48, 52, 55],  # C major
        [43, 47, 50],  # G major
    ]
    scale = [57, 59, 60, 62, 64, 67, 69, 72, 74, 76]
    lead_patterns = [
        [0, 2, 4, 7, 4, 2, 0, -1],
        [2, 4, 7, 9, 7, 4, 2, 0],
        [4, 7, 9, 7, 4, 2, 0, 2],
        [7, 4, 2, 0, 2, 4, 7, 9],
    ]
    for b in range(bars):
        chord_i = b % 4
        t0 = b * bar
        root = roots[chord_i]
        chord = chords[chord_i]
        # Pad: warm, slow, wide.
        for j, note in enumerate(chord):
            pad = tone(midi(note), bar * 0.98, 0.042 if title else 0.035, "tri", 0.25, 0.2, 0.75, 0.5, 0.002, 1800.0)
            add(buf, t0, pad, -0.35 + j * 0.35)
        # Bass: root eighths or quarters.
        steps = 8 if not title else 4
        for k in range(steps):
            note = root + (12 if k % 4 == 3 and not title else 0)
            dur = (bar / steps) * 0.82
            bass = tone(midi(note), dur, 0.11 if not title else 0.08, "saw", 0.005, 0.08, 0.55, 0.05, 0.0, 520.0)
            add(buf, t0 + k * (bar / steps), bass, 0.0)
        # Arpeggio: sixteenths, panned.
        arp_steps = 16
        for k in range(arp_steps):
            note = chord[k % len(chord)] + (12 if (k // 4) % 2 else 0)
            arp = tone(midi(note), bar / arp_steps * 0.7, 0.028 if not title else 0.022, "square", 0.002, 0.04, 0.2, 0.03)
            add(buf, t0 + k * (bar / arp_steps), arp, 0.55 if k % 2 else -0.55)
        # Lead melody: half-bar phrases, sparse on title.
        if (not title and b % 2 == 0) or (title and b % 4 == 2):
            pattern = lead_patterns[b % len(lead_patterns)]
            for k, degree in enumerate(pattern):
                if degree < 0:
                    continue
                note = scale[degree % len(scale)] + (12 if degree >= len(scale) else 0)
                dur = beat * (0.45 if not title else 0.8)
                lead = tone(midi(note), dur, 0.05 if not title else 0.045, "saw", 0.01, 0.08, 0.55, 0.12, 0.006, 2400.0)
                add(buf, t0 + k * beat * 0.5, lead, -0.1)
        # Drums.
        if title:
            for beat_i in range(4):
                if beat_i in (0, 2):
                    add(buf, t0 + beat_i * beat, kick(0.3, 0.35), 0.0)
                if beat_i in (1, 3):
                    add(buf, t0 + beat_i * beat, snare(0.2, 0.14), 0.0)
                add(buf, t0 + beat_i * beat + beat * 0.5, hat(0.06, 0.06), 0.25)
        else:
            for beat_i in range(4):
                add(buf, t0 + beat_i * beat, kick(0.28, 0.45), 0.0)
                if beat_i in (1, 3):
                    add(buf, t0 + beat_i * beat, snare(0.2, 0.2), 0.0)
                    add(buf, t0 + beat_i * beat, clap(0.15, 0.12), 0.0)
                add(buf, t0 + beat_i * beat + beat * 0.5, hat(0.06, 0.09), -0.25)
                add(buf, t0 + beat_i * beat + beat * 0.25, hat(0.04, 0.04), 0.25)
                add(buf, t0 + beat_i * beat + beat * 0.75, hat(0.04, 0.04), -0.25)
        # Glitch fill every 8 bars.
        if not title and b % 8 == 7:
            for k in range(6):
                blip = tone(rng.uniform(600, 1800), 0.05, 0.05, "square", 0.001, 0.02, 0.1, 0.02)
                add(buf, t0 + bar - beat * 0.5 + k * 0.06, blip, rng.uniform(-0.7, 0.7))
    # Vinyl / room noise.
    noise = rng.normal(0.0, 1.0, n) * 0.0035
    buf[:, 0] += lowpass(noise, 5000.0)
    buf[:, 1] += lowpass(rng.normal(0.0, 1.0, n) * 0.0035, 5000.0)
    # Soft clip and normalize.
    buf = np.tanh(buf * 1.6) * 0.32
    peak = float(np.max(np.abs(buf)))
    if peak > 0:
        buf *= 0.12 / peak
    # 8ms fades avoid clicks at the loop seam.
    fade = int(0.008 * SR)
    buf[:fade] *= np.linspace(0, 1, fade)[:, None]
    buf[-fade:] *= np.linspace(1, 0, fade)[:, None]
    path = OUT / f"{name}.wav"
    write_wav(path, buf)
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", str(path), "-c:a", "libvorbis", "-q:a", "5", str(OUT / f"{name}.ogg")], check=True)
    path.unlink()
    print("music", name, f"{total:.1f}s")


def write_wav(path: Path, stereo: np.ndarray) -> None:
    data = np.clip(stereo, -1.0, 1.0)
    pcm = (data * 32767.0).astype("<i2")
    with wave.open(str(path), "wb") as f:
        f.setnchannels(2)
        f.setsampwidth(2)
        f.setframerate(SR)
        f.writeframes(pcm.tobytes())


def write_sfx(name: str, mono: np.ndarray, amp: float = 0.7) -> None:
    mono = np.asarray(mono, dtype=np.float64)
    peak = float(np.max(np.abs(mono))) or 1.0
    mono = mono / peak * amp * 0.45
    stereo = np.stack([mono, mono], axis=1)
    pcm = (np.clip(stereo, -1.0, 1.0) * 32767.0).astype("<i2")
    with wave.open(str(OUT / f"{name}.wav"), "wb") as f:
        f.setnchannels(2)
        f.setsampwidth(2)
        f.setframerate(SR)
        f.writeframes(pcm.tobytes())
    print("sfx", name, f"{mono.size / SR:.2f}s")


def sweep(dur: float, f0: float, f1: float, amp: float, kind: str = "sine") -> np.ndarray:
    n = int(dur * SR)
    t = np.arange(n) / SR
    freq = f0 + (f1 - f0) * (t / dur)
    phase = 2.0 * math.pi * np.cumsum(freq) / SR
    return wave_shape(phase, kind) * np.exp(-t * 5.0) * amp


def chord(notes: list[float], dur: float, amp: float, kind: str = "saw") -> np.ndarray:
    out = np.zeros(int(dur * SR))
    for i, note in enumerate(notes):
        out += tone(midi(note), dur, amp / len(notes), kind, 0.01, 0.2, 0.5, 0.4, 0.003, 3000.0)
    return out


def mix(*parts: np.ndarray) -> np.ndarray:
    out = np.zeros(max(p.size for p in parts))
    for p in parts:
        out[: p.size] += p
    return out


def main() -> None:
    render_music("music_title", 96.0, 16, True)
    render_music("music_gameplay", 128.0, 16, False)

    click = mix(tone(1320, 0.06, 0.35, "sine", 0.001, 0.02, 0.2, 0.03), tone(1760, 0.05, 0.2, "sine", 0.001, 0.02, 0.2, 0.03))
    write_sfx("ui_confirm", click, 0.55)
    write_sfx("ui_cancel", tone(660, 0.12, 0.3, "square", 0.002, 0.03, 0.3, 0.08), 0.5)
    write_sfx("jam_action", tone(420, 0.09, 0.25, "tri", 0.001, 0.02, 0.3, 0.05), 0.5)
    build = np.concatenate([tone(523, 0.1, 0.25, "square", 0.001, 0.03, 0.4, 0.05), tone(659, 0.1, 0.25, "square", 0.001, 0.03, 0.4, 0.05), tone(784, 0.18, 0.3, "square", 0.001, 0.03, 0.5, 0.08)])
    write_sfx("jam_build", build, 0.6)
    bug = sweep(0.22, 180, 90, 0.5, "saw") + highpass(rng.normal(0, 0.3, int(0.22 * SR)), 2000)
    write_sfx("jam_bug", bug, 0.55)
    fix = np.concatenate([tone(880, 0.1, 0.3, "sine", 0.001, 0.03, 0.5, 0.05), tone(1174, 0.1, 0.3, "sine", 0.001, 0.03, 0.5, 0.05), tone(1568, 0.25, 0.35, "sine", 0.001, 0.05, 0.5, 0.15)])
    write_sfx("jam_fix", fix, 0.6)
    wrong = (sweep(0.25, 220, 160, 0.4, "square") + sweep(0.25, 233, 170, 0.4, "square")) * 0.5
    write_sfx("jam_wrong", wrong, 0.55)
    crash = np.concatenate([rng.normal(0, 0.7, int(0.3 * SR)) * np.exp(-np.arange(int(0.3 * SR)) / SR * 8), sweep(0.4, 90, 40, 0.6, "sine")])
    write_sfx("jam_crash", crash, 0.7)
    phase = sweep(0.7, 300, 1400, 0.35, "saw") + sweep(0.7, 150, 700, 0.2, "sine")
    write_sfx("jam_phase", phase, 0.6)
    write_sfx("jam_tick", tone(1500, 0.035, 0.4, "square", 0.0005, 0.01, 0.1, 0.01), 0.5)
    ship = chord([60, 64, 67, 72], 1.2, 0.6, "saw")
    write_sfx("jam_ship", ship, 0.65)
    coffee = highpass(rng.normal(0, 0.5, int(0.35 * SR)), 1000) * np.exp(-np.arange(int(0.35 * SR)) / SR * 7)
    write_sfx("jam_coffee", coffee, 0.45)
    crunch = np.concatenate([chord([40, 47, 52], 0.35, 0.8, "saw"), sweep(0.2, 90, 60, 0.4, "square")])
    write_sfx("jam_crunch", crunch, 0.6)
    morale = np.concatenate([tone(660, 0.08, 0.3, "sine", 0.001, 0.03, 0.4, 0.03), tone(880, 0.14, 0.3, "sine", 0.001, 0.03, 0.4, 0.06)])
    write_sfx("jam_morale", morale, 0.5)
    event = tone(392, 0.5, 0.3, "tri", 0.005, 0.2, 0.4, 0.3, 0.01, 2000)
    write_sfx("jam_event", event, 0.5)
    rival = np.concatenate([tone(300, 0.08, 0.3, "square"), tone(260, 0.08, 0.3, "square"), tone(220, 0.15, 0.3, "square")])
    write_sfx("jam_rival", rival, 0.5)
    write_sfx("game_pause", tone(440, 0.1, 0.25, "sine", 0.001, 0.03, 0.3, 0.04), 0.45)
    victory = np.concatenate([chord([60, 64, 67], 0.3, 0.5), chord([65, 69, 72], 0.3, 0.5), chord([67, 71, 74, 79], 0.8, 0.7)])
    write_sfx("game_victory", victory, 0.65)
    defeat = np.concatenate([chord([57, 60, 64], 0.4, 0.4), chord([55, 59, 62], 0.4, 0.4), chord([53, 56, 60], 0.8, 0.45)])
    write_sfx("game_defeat", defeat, 0.6)


if __name__ == "__main__":
    main()
