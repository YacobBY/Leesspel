# SPDX-License-Identifier: GPL-3.0-or-later
"""De bouwstenen van alle geluid: tonen, geruis, stemmetjes, tokkels, galm, luidheid en het wegschrijven als Ogg Vorbis.

Alles is uitgerekend, behalve de roepjes van de dierentaal: die komen uit echte opnames (knip.py). Elk toeval heeft een vast zaadje (de naam van het geluid),
dus twee keer maken geeft dezelfde bestanden. Een geluid is een numpy-rij van floats op HZ, sterkte ongeveer -1 tot 1.
"""
import os, subprocess, zlib
import numpy as np
from scipy import signal
from scipy.ndimage import maximum_filter1d, uniform_filter1d

HZ = 44100
PAK = {}          # wat pas met een latere aflevering meekomt: 'geluid/plop', 'sfeer/regen', 'muziek/dorp' of 'stem/das' -> naam van het pakket (afl2.py)

def toeval(naam):
    return np.random.default_rng(zlib.crc32(naam.encode()))

def n_(s):
    return max(1, int(round(s * HZ)))

def lijn(d, *punten):
    """Een kromme over d seconden door (tijd 0..1, waarde); tijden mogen weg: dan gelijk verdeeld."""
    if not isinstance(punten[0], tuple): punten = [(i / max(1, len(punten) - 1), p) for i, p in enumerate(punten)]
    t, v = zip(*punten)
    return np.interp(np.linspace(0, 1, n_(d)), t, v)

def glij(d, *hz):
    """Toonhoogte die glijdt; tussen de punten gelijkmatig in toonafstand."""
    punten = hz if isinstance(hz[0], tuple) else [(i / max(1, len(hz) - 1), h) for i, h in enumerate(hz)]
    return np.exp(lijn(d, *[(t, np.log(h)) for t, h in punten]))

def omhul(d, op=0.004, af=None, houd=0.0, macht=1.0):
    """Sterkte: zacht inzetten in `op` s, `houd` s vol, dan uitsterven (60 dB zachter na `af` s). Eindigt altijd op nul."""
    n = n_(d)
    t = np.arange(n) / HZ
    af = af or max(0.01, d - op - houd)
    e = np.where(t < op, 0.5 - 0.5 * np.cos(np.pi * np.minimum(t / max(op, 1e-6), 1)), 1.0)
    e = e * 10 ** (-3 * np.maximum(0, t - op - houd) / af) ** macht
    los = min(n, max(8, n_(min(0.02, d * 0.2))))
    e[-los:] *= 0.5 + 0.5 * np.cos(np.linspace(0, np.pi, los))
    return e

def bol(d, op=0.3, af=0.3):
    """Een ronde boog: op in het eerste deel, vol, af in het laatste deel (delen van d)."""
    n = n_(d); t = np.linspace(0, 1, n)
    e = np.minimum(1, np.minimum(t / max(op, 1e-6), (1 - t) / max(af, 1e-6)))
    return np.sin(np.clip(e, 0, 1) * np.pi / 2) ** 2

def toon(f, boven=(1,), fase=0.0):
    """Een toon met boventonen. f: kromme in Hz; boven: sterkte van de eerste, tweede ... Boven 15 kHz valt weg."""
    p = 2 * np.pi * np.cumsum(f) / HZ
    uit = np.zeros(len(f))
    for k, a in enumerate(boven, 1):
        if a: uit += a * np.sin(k * p + fase * k) * np.clip((15000 - k * f) / 2000, 0, 1)
    return uit

def staven(d, delen, op=0.001):
    """Iets hards dat naklinkt (bel, glas, hout, blik): delen = [(Hz, sterkte, naklank in s tot -60 dB), ...]"""
    t = np.arange(n_(d)) / HZ
    uit = sum(a * np.sin(2 * np.pi * f * t + 0.7 * i) * 10 ** (-3 * t / q) for i, (f, a, q) in enumerate(delen))
    return uit * omhul(d, op, 1e9)

def ruis(d, r, laag=20, hoog=15000, helling=0.0, rond=False):
    """Geruis tussen laag en hoog Hz; helling in dB per octaaf. rond=True: begin en eind sluiten precies op elkaar aan."""
    n = n_(d); m = n if rond else n + 4096
    f = np.fft.rfftfreq(m, 1 / HZ); f[0] = 1e-3
    s = (r.normal(size=len(f)) + 1j * r.normal(size=len(f))) / np.sqrt(1 + (laag / f) ** 6) / np.sqrt(1 + (f / hoog) ** 6)
    s = s * (f / 1000.0) ** (helling / 6.02) if helling else s
    s[0] = 0
    x = np.fft.irfft(s, m)[:n]
    return x / (np.sqrt(np.mean(x * x)) + 1e-9) * 0.25

def ruisglij(d, r, f, breed=0.5):
    """Geruis rond een schuivende toonhoogte (f: kromme in Hz, breed in octaven): wind, zwiep, adem."""
    n = n_(d); N, H = 1024, 256
    x = r.normal(size=n + 2 * N); uit = np.zeros(n + 2 * N); w = np.hanning(N)
    lf = np.log2(np.maximum(np.fft.rfftfreq(N, 1 / HZ), 1))
    for i in range(0, n + N, H):
        c = np.log2(f[min(n - 1, max(0, i - N // 2))])
        uit[i:i + N] += w * np.fft.irfft(np.fft.rfft(x[i:i + N] * w) * np.exp(-0.5 * ((lf - c) / breed) ** 2), N)
    uit = uit[N:N + n]
    return uit / (np.sqrt(np.mean(uit * uit)) + 1e-9) * 0.25

def filter_(x, soort, f, orde=2):
    return signal.sosfilt(signal.butter(orde, f, soort, fs=HZ, output='sos'), x)

def stem(f, klanken, tril=0.0, hz=5.5, schor=0.0, r=None, val=-9.0, breed=1.0):
    """Een dierenstem: keelklank met een veranderende mondvorm.
    f: toonhoogte (Hz); klanken: [(tijd 0..1, (F1, F2, F3)), ...]; tril: trilling in delen; schor: 0..1 geruis erdoor."""
    n = len(f); t = np.arange(n) / HZ; u = np.linspace(0, 1, n)
    f = f * (1 + tril * np.sin(2 * np.pi * hz * t))
    if schor and r is not None:
        w = uniform_filter1d(r.normal(size=n), 60); f = f * (1 + 0.25 * schor * w / (np.std(w) + 1e-9) * 0.3)
    p = 2 * np.pi * np.cumsum(f) / HZ
    tijden = [k[0] for k in klanken]
    F = [np.interp(u, tijden, [k[1][j] for k in klanken]) for j in range(3)]
    def mond(h):
        return sum(g / (1 + ((h - c) / (b * breed)) ** 2) for c, b, g in zip(F, (90, 130, 200), (1.0, 0.7, 0.35))) + 0.012
    uit = np.zeros(n)
    for k in range(1, int(min(60, 9000 / max(60, f.min()))) + 1):
        h = k * f
        uit += np.sin(k * p + 0.3 * k * k) * mond(h) * 10 ** (val * np.log2(k) / 20) * np.clip((11000 - h) / 2000, 0, 1)
    if schor and r is not None:
        a = ruis(n / HZ, r, 300, 4200)
        uit += schor * sum(filter_(a, 'band', [max(80, np.mean(c) * 0.8), np.mean(c) * 1.25], 1) for c in F) * (np.std(uit) / 0.12)
    return uit

A, E_, I, O, U_ = (850, 1250, 2700), (550, 1900, 2600), (320, 2300, 3000), (500, 900, 2500), (340, 750, 2400)   # mondvormen

def snaar(hz, d, r, dof=0.5, lang=0.996, pluk=0.13):
    """Een getokkelde snaar (Karplus-Strong). dof: 0 = helder, 1 = mat; lang: hoeveel er per trilling overblijft; pluk: waar."""
    lus = HZ / hz - 0.5; N = int(lus); s = lus - N
    x = np.zeros(n_(d)); b = r.uniform(-1, 1, N)
    b = filter_(np.tile(b, 3), 'low', min(18000, 1500 + (1 - dof) * 9000), 1)[N:2 * N]
    k = max(1, int(N * pluk)); b = b - np.roll(b, k)
    x[:min(N, len(x))] = (b - b.mean())[:len(x)]
    # lus: vertraging N+s, met een zachte demping van de boventonen
    a = np.zeros(N + 3); a[0] = 1
    a[N] -= lang * 0.5 * (1 - s); a[N + 1] -= lang * 0.5; a[N + 2] -= lang * 0.5 * s
    y = signal.lfilter([1], a, x)
    return y / (np.abs(y).max() + 1e-9) * omhul(d, 0.0015, 1e9)

def leg(uit, x, bij, sterkte=1.0):
    """Tel x op bij uit, vanaf `bij` seconden; wat buiten valt gaat weg."""
    i = int(round(bij * HZ))
    if i < 0: x = x[-i:]; i = 0
    m = min(len(x), len(uit) - i)
    if m > 0: uit[i:i + m] += x[:m] * sterkte

def leg_rond(uit, x, bij, sterkte=1.0):
    """Als leg, maar wat over het eind heen steekt komt vooraan terug."""
    np.add.at(uit, (int(round(bij * HZ)) + np.arange(len(x))) % len(uit), x * sterkte)

def rij(d, *delen):
    uit = np.zeros(n_(d))
    for deel in delen: leg(uit, *deel)
    return uit

_galm = {}
def galm(x, nat=0.18, lang=0.6, donker=3500, uitloop=None):
    """Een kleine, warme ruimte. uitloop: zoveel s langer mag het worden."""
    k = (lang, donker)
    if k not in _galm:
        r = toeval('galm%s' % (k,)); m = n_(lang)
        i = ruis(lang, r, 200, donker) * 10 ** (-3 * np.arange(m) / m) * np.minimum(1, np.arange(m) / (0.012 * HZ))
        _galm[k] = i / np.sqrt(np.sum(i * i))
    y = signal.fftconvolve(x, _galm[k])
    u = int(HZ * (uitloop if uitloop is not None else lang * 0.6))
    uit = np.zeros(len(x) + u); uit[:len(x)] = x; uit += nat * y[:len(uit)] if len(y) >= len(uit) else nat * np.pad(y, (0, len(uit) - len(y)))
    m = min(len(uit), n_(0.03)); uit[-m:] *= 0.5 + 0.5 * np.cos(np.linspace(0, np.pi, m))
    return uit

# ------------------------------------------------------------------ luidheid (ITU-R BS.1770, K-weging)

def _kweeg(x, hz=HZ):
    def bq(b0, b1, b2, a0, a1, a2): return [b0 / a0, b1 / a0, b2 / a0, 1, a1 / a0, a2 / a0]
    G, Q, fc = 3.999843853973347, 0.7071752369554196, 1681.974450955533
    K = np.tan(np.pi * fc / hz); Vh = 10 ** (G / 20); Vb = Vh ** 0.4996667741545416
    s1 = bq(Vh + Vb * K / Q + K * K, 2 * (K * K - Vh), Vh - Vb * K / Q + K * K, 1 + K / Q + K * K, 2 * (K * K - 1), 1 - K / Q + K * K)
    Q, fc = 0.5003270373238773, 38.13547087602444
    K = np.tan(np.pi * fc / hz)
    s2 = bq(1, -2, 1, 1 + K / Q + K * K, 2 * (K * K - 1), 1 - K / Q + K * K); s2[:3] = [1, -2, 1]
    return signal.sosfilt([s1, s2], x)

def luid_kort(x, venster=0.12, hz=HZ):
    """De luidste `venster` s, in LUFS: maat voor korte geluiden."""
    k = _kweeg(np.pad(x, n_(0.01)), hz) ** 2; w = min(len(k), int(venster * hz))
    c = np.cumsum(np.insert(k, 0, 0)); m = (c[w:] - c[:-w]) / (venster * hz)
    return -0.691 + 10 * np.log10(m.max() + 1e-12)

def luid_verloop(x, venster=0.4, stap=0.1, hz=HZ):
    k = _kweeg(x, hz) ** 2; c = np.cumsum(np.insert(k, 0, 0)); w, s = int(venster * hz), int(stap * hz)
    i = np.arange(0, max(1, len(k) - w), s)
    return -0.691 + 10 * np.log10((c[np.minimum(i + w, len(k))] - c[i]) / w + 1e-12)

def luid(x, hz=HZ):
    """Luidheid van een lang stuk, in LUFS, met de poorten van BS.1770."""
    v = luid_verloop(x, hz=hz); v = v[v > -70]
    if not len(v): return -99.0
    e = lambda w: 10 * np.log10(np.mean(10 ** (w / 10)))
    return e(v[v > e(v) - 10])

def begrens(x, top=0.7):
    """Haalt uitschieters eraf zonder klik: de sterkte zakt een paar milliseconden ervoor al."""
    a = np.abs(x)
    if a.max() <= top: return x
    w = n_(0.004) | 1
    g = np.minimum(1, top / np.maximum(maximum_filter1d(a, 2 * w + 1), 1e-9))
    return np.clip(x * uniform_filter1d(g, w), -top, top)

def op_sterkte(x, doel, meet=luid_kort, top=0.7):
    for _ in range(3): x = begrens(x * 10 ** ((doel - meet(x)) / 20), top)
    return x

def klikken(x):
    """Sprongen in de golf die er niet horen: een enkele tel waar de golf veel harder knikt dan vlak ervoor en erna."""
    d = np.abs(np.diff(x, 3)); om = uniform_filter1d(d, 441)
    return np.nonzero((d > 14 * om) & (d > 0.02))[0] / HZ

# ------------------------------------------------------------------ bestanden

def schrijf(pad, x, hz=32000, kwaliteit=1.0):
    """Mono Ogg Vorbis, elke keer dezelfde bytes."""
    if hz != HZ:
        g = np.gcd(hz, HZ); x = signal.resample_poly(x, hz // g, HZ // g, window=('kaiser', 8.0))
    os.makedirs(os.path.dirname(pad), exist_ok=True)
    p = subprocess.run(['ffmpeg', '-v', 'error', '-y', '-f', 'f32le', '-ar', str(hz), '-ac', '1', '-i', '-', '-map_metadata', '-1',
        '-c:a', 'libvorbis', '-q:a', str(kwaliteit), '-fflags', '+bitexact', '-flags:a', '+bitexact', '-f', 'ogg', pad + '.half'],
        input=np.clip(x, -1, 1).astype('<f4').tobytes(), capture_output=True)
    if p.returncode: raise RuntimeError(p.stderr.decode())
    os.replace(pad + '.half', pad)            # nooit een half bestand in het spel

def lees(pad):
    """Een Ogg weer als rij op HZ."""
    p = subprocess.run(['ffmpeg', '-v', 'error', '-i', pad, '-f', 'f32le', '-ac', '1', '-ar', str(HZ), '-'], capture_output=True)
    if p.returncode: raise RuntimeError(pad + ': ' + p.stderr.decode())
    return np.frombuffer(p.stdout, '<f4').astype(float)
