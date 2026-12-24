"""A menü, a cinematic és a szél hangjait állítja elő (numpy + ffmpeg).

Futtatás a repó gyökeréből: python3 tools/scripts/make_audio.py
A cinematic időpontjai a game/scripts/intro/intro.gd fájléval egyeznek.
"""
import subprocess
from pathlib import Path

import numpy as np

RATE = 44100
OUT = Path("game/audio")
rng = np.random.default_rng(442)


def axis(seconds):
    return np.arange(int(seconds * RATE)) / RATE


def band_noise(seconds, low, high, slope=1.0):
    """Hurokba köthető sávzaj: a spektrumot formázza, ezért a vége illik az elejéhez."""
    n = int(seconds * RATE)
    freqs = np.fft.rfftfreq(n, 1 / RATE)
    shape = 1 / (1 + (low / np.maximum(freqs, 1)) ** 4) / (1 + (freqs / high) ** 4)
    shape /= np.maximum(freqs, 20) ** (slope / 2)
    spectrum = shape * np.exp(2j * np.pi * rng.random(freqs.size))
    out = np.fft.irfft(spectrum, n)
    return out / np.std(out) * 0.2


def slow(seconds, period, low, high, phase=0.0):
    """Lassú hullámzás; a periódusok száma egész, hogy a hurok ne ugorjon."""
    cycles = max(round(seconds / period), 1)
    wave = 0.5 + 0.5 * np.sin(2 * np.pi * (cycles * axis(seconds) / seconds + phase))
    return low + (high - low) * wave


def wind(seconds):
    out = []
    for side in range(2):
        body = band_noise(seconds, 90, 420) * slow(seconds, 11, 0.5, 1.0, side * 0.2)
        howl = band_noise(seconds, 480, 620, 0) * slow(seconds, 7, 0.0, 0.4, 0.3 + side * 0.15)
        air = band_noise(seconds, 1500, 5000) * slow(seconds, 5, 0.05, 0.2, 0.6 - side * 0.1)
        out.append(body + howl + air)
    return np.stack(out, 1)


def curve(t, points):
    xs, ys = zip(*points)
    return np.interp(t, xs, ys)


def echo(signal, time, feedback, mix, wrap=False):
    """Pingpong-visszhang. wrap=True esetén a farok a hurok elejére kerül."""
    out = signal.copy()
    tap = signal
    for i in range(1, 9):
        shift = int(time * RATE * i)
        tap = tap[:, ::-1] * feedback
        moved = np.roll(tap, shift, 0)
        if not wrap:
            moved[:shift] = 0
        out += moved * mix
    return out


def pan(mono, position):
    return np.stack([mono * np.sqrt((1 - position) / 2), mono * np.sqrt((1 + position) / 2)], 1)


def save(name, signal, peak=0.8, quality=5):
    signal = np.tanh(signal / np.max(np.abs(signal)) * 1.1) / np.tanh(1.1) * peak
    path = OUT / name
    path.parent.mkdir(parents=True, exist_ok=True)
    subprocess.run(
        ["ffmpeg", "-y", "-loglevel", "error", "-f", "f32le", "-ar", str(RATE), "-ac", str(signal.shape[1]),
         "-i", "-", "-c:a", "libvorbis", "-q:a", str(quality), str(path)],
        input=signal.astype("<f4").tobytes(), check=True)


def pad_chord(notes, seconds, cutoff):
    """Elhangolt, lágy fűrészfogak részhangokból."""
    t = axis(seconds)
    out = np.zeros((t.size, 2))
    for i, freq in enumerate(notes):
        for detune in (-0.35, 0.3):
            tone = np.zeros(t.size)
            for k in range(1, 9):
                partial = (freq + detune) * k
                tone += np.sin(2 * np.pi * partial * t + rng.random() * 6.28) / k / (1 + (partial / cutoff) ** 2)
            out += pan(tone, np.clip(detune * 1.6 + (i - 1.5) * 0.15, -0.9, 0.9))
    return out


def make_menu():
    chord_time, chords = 12.0, [
        [73.42, 146.83, 220.0, 329.63], [58.27, 116.54, 174.61, 293.66],
        [87.31, 130.81, 220.0, 349.23], [65.41, 130.81, 196.0, 293.66]]
    total = chord_time * len(chords)
    n = int(total * RATE)
    music = np.zeros((n, 2))
    overlap = 4.0
    for i, notes in enumerate(chords):
        length = chord_time + overlap
        chord = pad_chord(notes, length, 520)
        t = axis(length)
        envelope = np.sin(np.pi / 2 * np.clip(np.minimum(t / overlap, (length - t) / overlap), 0, 1)) ** 2
        index = (np.arange(t.size) + int(i * chord_time * RATE)) % n
        music[index] += chord * envelope[:, None] * 0.16
    # Tizenkét halk jel, az utolsó magasabban: valaki válaszol.
    pings = np.zeros((n, 2))
    scale = [587.33, 698.46, 880.0, 587.33, 1046.5, 880.0, 698.46, 587.33, 880.0, 783.99, 698.46, 1174.66]
    t = axis(3.0)
    for i, freq in enumerate(scale):
        tone = np.sin(2 * np.pi * freq * t + 0.6 * np.sin(2 * np.pi * freq * 2.01 * t) * np.exp(-t * 6)) * np.exp(-t * 2.6)
        start = int((i * 4.0 + 2.0) * RATE)
        pings[start:start + t.size] += pan(tone, 0.7 * np.sin(i * 2.4))[: n - start] * 0.16
    music += echo(pings, 0.75, 0.62, 0.7, wrap=True)
    save("music/menu.ogg", music + wind(total) * 0.55, 0.62)


def murmur(seconds, pitch, syllables):
    """Szavak nélküli gépi beszéd: impulzussor, két mozgó formánssal."""
    t = axis(seconds)
    phase = np.cumsum(pitch * (1 + 0.04 * np.sin(2 * np.pi * 1.3 * t) - 0.08 * t / seconds)) / RATE
    out = np.zeros(t.size)
    f1 = 420 + 220 * np.interp(t, np.linspace(0, seconds, syllables), rng.random(syllables))
    f2 = 1100 + 900 * np.interp(t, np.linspace(0, seconds, syllables), rng.random(syllables))
    for k in range(1, 28):
        freq = pitch * k
        gain = np.exp(-((freq - f1) / 130) ** 2) + 0.5 * np.exp(-((freq - f2) / 200) ** 2)
        out += np.sin(2 * np.pi * phase * k) * gain
    beat = (t * syllables / seconds) % 1
    return out * np.sin(np.pi * np.clip(beat * 1.15, 0, 1)) ** 0.6


def make_intro():
    total = 52.0
    t = axis(total)
    mix = wind(total) * curve(t, [(0, 0), (2, 0.5), (6, 0.6), (8, 1.4), (20, 1.7), (28, 1.5), (31.9, 3.4),
                                  (32, 0), (33, 0), (36, 0.25), (42, 0.35), (46, 0.8), (52, 0.8)])[:, None]
    roar = band_noise(total, 40, 160) * curve(t, [(0, 0), (6, 0), (6.4, 1.6), (20, 1.4), (28, 1.8), (31.9, 5), (32, 0), (52, 0)])
    mix += pan(roar, 0)
    # A sípolás ritmust kap, mintha adatátvitel lenne.
    whine = sum(np.sin(2 * np.pi * f * t + 1.5 * np.sin(2 * np.pi * w * t)) for f, w in ((2210, 0.31), (2637, 0.23), (3318, 0.17)))
    bits = rng.random(int(total * 16) + 1) > 0.45
    gate = np.convolve(bits[(t * 16).astype(int)].astype(float), np.ones(180) / 180, "same")
    depth = curve(t, [(0, 0), (8, 0), (15, 0.95), (52, 0.95)])
    whine *= (1 - depth + depth * gate) * curve(t, [(0, 0), (1.5, 0.02), (6, 0.045), (14, 0.07), (28, 0.06), (31.95, 0.13), (32, 0), (52, 0)])
    mix += echo(pan(whine, 0.15), 0.18, 0.5, 0.35) * (t < 32)[:, None]
    # Lüktető mély hang a zuhanás alatt.
    drone = np.sin(2 * np.pi * np.cumsum(curve(t, [(0, 36), (28, 44), (32, 62), (52, 62)])) / RATE)
    drone += 0.5 * np.sin(2 * np.pi * np.cumsum(curve(t, [(0, 54.3), (28, 66.4), (32, 93.5), (52, 93.5)])) / RATE)
    mix += pan(drone * curve(t, [(0, 0), (5, 0.08), (8, 0.4), (28, 0.45), (31.95, 0.9), (32, 0), (52, 0)]), 0)

    def put(signal, at, gain=1.0):
        start = int(at * RATE)
        mix[start:start + len(signal)] += signal[: len(mix) - start] * gain

    # Őrjel három mondata, a feliratokkal együtt.
    for at, length, count in ((20.6, 1.9, 7), (23.0, 1.7, 6), (25.3, 2.0, 8)):
        voice = murmur(length, 98, count)
        voice = np.concatenate([voice, np.zeros(int(1.4 * RATE))])
        put(echo(pan(voice, -0.1), 0.11, 0.55, 0.5), at, 0.34)
        s = axis(0.12)
        put(pan(np.sin(2 * np.pi * 1318 * s) * np.exp(-s * 30), 0), at - 0.15, 0.25)
    # 32 mp: egyetlen torz fémhang.
    s = axis(1.6)
    clang = sum(np.sin(2 * np.pi * f * s + 3 * np.sin(2 * np.pi * f * 0.51 * s) * np.exp(-s * 9)) * np.exp(-s * d)
                for f, d in ((131, 3), (347, 5), (611, 7), (1130, 9), (1987, 12)))
    clang = np.tanh(clang * 1.8 + band_noise(1.6, 300, 6000, 0) * 6 * np.exp(-s * 16))
    put(pan(clang, 0), 32.0, 1.6)
    # Lélegzetek, és a felfelé pergő szemcsék.
    for at, length, low in ((34.6, 1.3, 700), (36.3, 1.7, 420), (38.6, 1.3, 750), (40.2, 1.8, 420), (43.2, 1.4, 800), (45.0, 1.9, 420)):
        s = axis(length)
        breath = band_noise(length, low, low * 2.4, 0) * np.sin(np.pi * s / length) ** 1.6
        put(pan(breath, 0), at, 0.75)
    grains = np.zeros((int(9.5 * RATE), 2))
    s = axis(0.05)
    for i in range(420):
        at = 9.4 * rng.beta(2.2, 2.0)
        freq = 1800 + 420 * at + rng.normal() * 260
        grain = np.sin(2 * np.pi * freq * s) * np.exp(-s * 130) * rng.random()
        start = min(int(at * RATE), len(grains) - s.size)
        grains[start:start + s.size] += pan(grain, rng.uniform(-0.8, 0.8))
    put(echo(grains, 0.09, 0.5, 0.4), 33.2, 0.2)
    # Messze egy rádió recseg: a 4-es adása, szavak nélkül.
    s = axis(5.0)
    crackle = band_noise(5.0, 900, 2600, 0) * (0.35 + 0.65 * (rng.random(int(5 * 22) + 1)[(s * 22).astype(int)] > 0.5))
    crackle = crackle * 0.5 + murmur(5.0, 132, 17) * 0.13
    put(echo(pan(crackle * np.sin(np.pi * s / 5) ** 0.7, 0.55), 0.23, 0.4, 0.4), 45.2, 0.42)
    save("music/intro.ogg", mix, 0.85)


def make_ui():
    s = axis(0.07)
    save("sfx/ui_hover.ogg", pan(np.sin(2 * np.pi * 1480 * s) * np.exp(-s * 70), 0), 0.16)
    s = axis(0.32)
    tone = np.sin(2 * np.pi * 740 * s) * np.exp(-s * 26)
    late = np.clip(s - 0.07, 0, None)
    tone += (s > 0.07) * np.sin(2 * np.pi * 1108.7 * late) * np.exp(-late * 18)
    save("sfx/ui_accept.ogg", pan(tone, 0), 0.32)


if __name__ == "__main__":
    make_menu()
    make_intro()
    save("music/wind.ogg", wind(32.0), 0.6)
    make_ui()
