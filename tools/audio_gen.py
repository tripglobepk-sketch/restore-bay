#!/usr/bin/env python3
"""Procedural sound design for RESTORE BAY.

Every sample is synthesised from scratch (no sampled material), so the audio is
100% original. Mono 16 bit WAV, short loops for the tools.
"""
import os
import numpy as np

HERE = os.path.dirname(__file__)
OUT = os.path.join(HERE, "..", "assets", "audio")
SR = 44100
RNG = np.random.default_rng(11)


def env(n, attack=0.005, decay=None, power=2.0):
    a = int(attack * SR)
    e = np.ones(n, dtype=np.float32)
    if a > 0:
        e[:a] = np.linspace(0, 1, a) ** 0.7
    if decay is not None:
        d = int(decay * SR)
        if d > 0:
            e[-d:] *= np.linspace(1, 0, d) ** power
    return e


def lowpass(x, cutoff):
    a = np.exp(-2 * np.pi * cutoff / SR)
    y = np.empty_like(x)
    acc = 0.0
    for i in range(x.size):
        acc = (1 - a) * x[i] + a * acc
        y[i] = acc
    return y


def highpass(x, cutoff):
    return x - lowpass(x, cutoff)


def norm(x, peak=0.86):
    m = np.max(np.abs(x)) or 1.0
    return (x / m * peak).astype(np.float32)


def write(name, x, loop=False):
    x = np.clip(x, -1, 1)
    if loop:
        # equal-power crossfade the seam
        n = int(0.04 * SR)
        x[:n] *= np.linspace(0, 1, n)
        x[-n:] *= np.linspace(1, 0, n)
    data = (x * 32767).astype(np.int16)
    import wave
    with wave.open(os.path.join(OUT, name + ".wav"), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(data.tobytes())
    print("   ", name, f"{x.size / SR:.2f}s")


def mix(*parts):
    n = max(p.size for p in parts)
    out = np.zeros(n, dtype=np.float32)
    for p in parts:
        out[: p.size] += p
    return out


def tone(freq, dur, wave_kind="sine", detune=0.0):
    n = int(dur * SR)
    t = np.arange(n) / SR
    if wave_kind == "sine":
        x = np.sin(2 * np.pi * (freq + detune) * t)
    elif wave_kind == "tri":
        x = 2 * np.abs(2 * ((t * freq) % 1) - 1) - 1
    else:
        x = (2 * ((t * freq) % 1) - 1) * 0.7 + np.sin(2 * np.pi * freq * t) * 0.5
    return x.astype(np.float32)


def noise(dur):
    return RNG.normal(0, 1, int(dur * SR)).astype(np.float32)


# ------------------------------------------------------------------ sounds
def ui_click():
    x = mix(tone(880, 0.06, "sine") * 0.5, tone(1320, 0.06, "sine") * 0.25,
            noise(0.06) * 0.06)
    write("ui_click", norm(x * env(x.size, 0.001, 0.05, 2.5), 0.55))


def ui_back():
    x = mix(tone(520, 0.12, "sine") * 0.6, tone(390, 0.12, "sine") * 0.4)
    write("ui_back", norm(x * env(x.size, 0.004, 0.09, 2.0), 0.5))


def ui_pop():
    n = int(0.16 * SR)
    t = np.arange(n) / SR
    f = 620 * np.exp(-t * 14) + 180
    x = np.sin(np.cumsum(2 * np.pi * f / SR)) * np.exp(-t * 18)
    x += noise(0.16) * 0.12 * np.exp(-t * 40)
    write("ui_pop", norm(x, 0.6))


def ui_error():
    x = mix(tone(220, 0.22, "tri") * 0.6, tone(196, 0.22, "tri") * 0.5)
    write("ui_error", norm(x * env(x.size, 0.004, 0.14), 0.5))


def spray_loop():
    d = 1.0
    n = noise(d)
    hi = highpass(n, 2200)
    mid = lowpass(highpass(n, 600), 3200)
    x = hi * 0.55 + mid * 0.45
    lfo = 0.82 + 0.18 * np.sin(2 * np.pi * 3.2 * np.arange(x.size) / SR)
    write("spray", norm(x * lfo, 0.5), loop=True)


def vacuum_loop():
    d = 1.0
    base = lowpass(noise(d), 420) * 1.4
    tone_hum = tone(112, d, "tri") * 0.25 + tone(224, d, "sine") * 0.12
    x = base + tone_hum
    write("vacuum", norm(x, 0.45), loop=True)


def scrub_loop():
    d = 1.0
    n = noise(d)
    x = lowpass(highpass(n, 900), 4200) * 0.8
    # rhythmic brushing
    t = np.arange(x.size) / SR
    gate = (np.sin(2 * np.pi * 4.5 * t) * 0.5 + 0.5) ** 1.5
    x = x * gate
    write("scrub", norm(x, 0.5), loop=True)


def polish_loop():
    d = 1.0
    n = noise(d)
    x = lowpass(n, 2600) * 0.35
    t = np.arange(x.size) / SR
    x += np.sin(2 * np.pi * 300 * t + 2 * np.sin(2 * np.pi * 2.0 * t)) * 0.12
    x *= 0.8 + 0.2 * np.sin(2 * np.pi * 1.5 * t)
    write("polish", norm(x, 0.4), loop=True)


def foam_loop():
    d = 1.2
    n = highpass(noise(d), 3000)
    t = np.arange(n.size) / SR
    gate = (np.sin(2 * np.pi * 7 * t) > -0.2).astype(np.float32)
    write("foam", norm(n * gate * 0.7, 0.42), loop=True)


def water_splash():
    d = 0.5
    n = noise(d)
    x = lowpass(highpass(n, 500), 6000)
    write("splash", norm(x * env(x.size, 0.005, 0.4, 1.6), 0.6))


def coin():
    n = int(0.5 * SR)
    t = np.arange(n) / SR
    x = np.zeros(n, dtype=np.float32)
    for i, (f, st) in enumerate([(1320, 0.0), (1760, 0.06), (2640, 0.12)]):
        s = int(st * SR)
        tt = t[: n - s]
        x[s:] += np.sin(2 * np.pi * f * tt) * np.exp(-tt * 6) * 0.4
    write("coin", norm(x, 0.6))


def star_chime(pitch=1.0):
    n = int(0.9 * SR)
    t = np.arange(n) / SR
    x = np.zeros(n, dtype=np.float32)
    for f in (660, 990, 1320):
        x += np.sin(2 * np.pi * f * pitch * t) * np.exp(-t * 4.5) * 0.3
    x += np.sin(2 * np.pi * 1980 * pitch * t) * np.exp(-t * 7) * 0.12
    write("star", norm(x * env(n, 0.002, 0.5), 0.55))


def success():
    n = int(1.4 * SR)
    t = np.arange(n) / SR
    x = np.zeros(n, dtype=np.float32)
    notes = [(523.25, 0.0), (659.25, 0.12), (783.99, 0.24), (1046.5, 0.36)]
    for f, st in notes:
        s = int(st * SR)
        tt = t[: n - s]
        bell = (np.sin(2 * np.pi * f * tt) + 0.4 * np.sin(2 * np.pi * f * 2 * tt) +
                0.18 * np.sin(2 * np.pi * f * 3 * tt))
        x[s:] += bell * np.exp(-tt * 3.2) * 0.28
    write("success", norm(x, 0.6))


def level_complete():
    n = int(2.6 * SR)
    t = np.arange(n) / SR
    x = np.zeros(n, dtype=np.float32)
    prog = [(392.0, 0.0, 0.5), (523.25, 0.25, 0.5), (659.25, 0.5, 0.6),
            (783.99, 0.75, 1.6), (523.25, 0.75, 1.6), (1046.5, 0.95, 1.4)]
    for f, st, dur in prog:
        s = int(st * SR)
        ln = min(n - s, int(dur * SR))
        tt = t[:ln]
        e = np.exp(-tt * 1.6) * (1 - np.exp(-tt * 60))
        x[s: s + ln] += (np.sin(2 * np.pi * f * tt) * 0.5 +
                         np.sin(2 * np.pi * f * 2 * tt) * 0.16) * e * 0.3
    write("level_complete", norm(x, 0.62))


def unlock():
    n = int(1.2 * SR)
    t = np.arange(n) / SR
    f = 320 * np.exp(t * 1.9)
    x = np.sin(np.cumsum(2 * np.pi * f / SR)) * np.exp(-t * 1.4)
    x += np.sin(np.cumsum(2 * np.pi * f * 2 / SR)) * 0.3 * np.exp(-t * 2.2)
    write("unlock", norm(x * env(n, 0.01, 0.4), 0.55))


def whoosh():
    d = 0.5
    n = int(d * SR)
    x = noise(d)
    a = np.exp(-np.abs(np.linspace(-3, 3, n))) ** 2
    x = lowpass(x, 1800) * a
    write("whoosh", norm(x, 0.42))


def reward():
    n = int(1.8 * SR)
    t = np.arange(n) / SR
    x = np.zeros(n, dtype=np.float32)
    for i in range(9):
        st = 0.07 * i
        f = RNG.choice([1046.5, 1318.5, 1568.0, 2093.0])
        s = int(st * SR)
        tt = t[: n - s]
        x[s:] += np.sin(2 * np.pi * f * tt) * np.exp(-tt * 8) * 0.16
    write("reward", norm(x, 0.5))


def menu_music():
    """Warm 24 s pad loop, I-vi-IV-V in C."""
    dur = 24.0
    n = int(dur * SR)
    t = np.arange(n) / SR
    x = np.zeros(n, dtype=np.float32)
    chords = [(261.63, 329.63, 392.0), (220.0, 261.63, 329.63),
              (174.61, 220.0, 261.63), (196.0, 246.94, 293.66)]
    bar = dur / len(chords) / 2
    for i in range(8):
        ch = chords[i // 2]
        st = i * bar
        s = int(st * SR)
        ln = min(n - s, int(bar * 1.25 * SR))
        tt = t[:ln]
        e = np.minimum(1, tt / (bar * 0.5)) * np.minimum(1, (ln / SR - tt) / (bar * 0.5))
        e = np.clip(e, 0, 1) ** 1.5
        for j, f in enumerate(ch):
            x[s: s + ln] += (np.sin(2 * np.pi * f * tt + j) * 0.16 +
                             np.sin(2 * np.pi * f * 2.002 * tt) * 0.04) * e
        # gentle arpeggio
        f = ch[(i % 3)] * 2
        x[s: s + ln] += np.sin(2 * np.pi * f * tt) * np.exp(-tt * 3) * 0.07 * e
    x = lowpass(x, 3800)
    write("music_menu", norm(x, 0.34), loop=True)


def garage_music():
    dur = 24.0
    n = int(dur * SR)
    t = np.arange(n) / SR
    x = np.zeros(n, dtype=np.float32)
    roots = [130.81, 164.81, 146.83, 174.61]
    step = dur / 8
    for i in range(8):
        s = int(i * step * SR)
        ln = min(n - s, int(step * SR))
        tt = t[:ln]
        root = roots[i // 2]
        bass = np.sin(2 * np.pi * root * tt) * 0.16 + np.sin(2 * np.pi * root * 2 * tt) * 0.05
        e = np.minimum(1, tt / 0.05) * np.exp(-tt * 1.2)
        x[s: s + ln] += bass * e
        for k, mult in enumerate((2, 3, 4)):
            st2 = s + int(k * step * 0.25 * SR)
            if st2 >= n:
                break
            ln2 = min(n - st2, int(0.9 * SR))
            tt2 = t[:ln2]
            pluck = np.sin(2 * np.pi * root * mult * tt2) * np.exp(-tt2 * 5) * 0.07
            x[st2: st2 + ln2] += pluck
        # soft shaker
        sh = highpass(noise(0.06), 4000) * 0.05
        for k in range(4):
            st3 = s + int(k * step * 0.5 * SR)
            if st3 + sh.size < n:
                x[st3: st3 + sh.size] += sh
    x = lowpass(x, 5200)
    write("music_garage", norm(x, 0.30), loop=True)


def main():
    global OUT
    os.makedirs(OUT, exist_ok=True)
    os.makedirs(os.path.join(OUT, "sfx"), exist_ok=True)
    root_out = OUT
    OUT = os.path.join(OUT, "sfx")
    print("audio")
    for fn in (ui_click, ui_back, ui_pop, ui_error, spray_loop, vacuum_loop,
               scrub_loop, polish_loop, foam_loop, water_splash, coin, star_chime,
               success, level_complete, unlock, whoosh, reward):
        fn()
    OUT = root_out
    menu_music()
    garage_music()


if __name__ == "__main__":
    main()
