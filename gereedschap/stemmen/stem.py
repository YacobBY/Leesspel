# SPDX-License-Identifier: GPL-3.0-or-later
"""Wat ankers.py, maak.py en keur.py delen: de modellen, terug laten verstaan, meten en afwerken.
Paden: STEMMEN_WERK (modellen en omgeving, zie inrichten.sh) en STEMMEN_TINYASR (map met tinyasr.wasm, het model en silero_vad)."""
import os, re, glob, json, difflib, subprocess, threading, numpy as np
from tekst import *; from ritme import Lijn, sterkte
os.environ.setdefault("HF_HOME", WERK + "/hf"); os.environ.setdefault("HF_HUB_OFFLINE", "1")
SR = 48000; LUFS = -20.0

# ------------------------------------------------------------------ modellen
def _cuda_bibliotheken():
    import ctypes
    for m in ("cublas", "cudnn"):                 # faster-whisper zoekt deze zelf niet in de omgeving
        for p in sorted(glob.glob(f"{WERK}/venv/lib/python*/site-packages/nvidia/{m}/lib/*.so*")):
            try: ctypes.CDLL(p, mode=ctypes.RTLD_GLOBAL)
            except OSError: pass
class Spreker:
    def __init__(s):
        import torch; from voxcpm import VoxCPM; torch.cuda.set_per_process_memory_fraction(min(1.0, 9.2e9 / torch.cuda.get_device_properties(0).total_memory))
        s.torch = torch; s.m = VoxCPM.from_pretrained("openbmb/VoxCPM2", load_denoiser=False); assert s.m.tts_model.sample_rate == SR
    def ontwerp(s, stijl, tekst, zaad):
        s.torch.manual_seed(zaad); return s.m.generate(text=f"({stijl}){tekst}", cfg_value=2.0, inference_timesteps=10)
    def zeg(s, tekst, wav, wavtekst, zaad, stappen=10):
        s.torch.manual_seed(zaad)
        return s.m.generate(text=tekst, prompt_wav_path=wav, prompt_text=wavtekst, reference_wav_path=wav, cfg_value=2.0, inference_timesteps=stappen)
class Meter:
    def __init__(s):
        _cuda_bibliotheken(); import torch, pyloudnorm, onnxruntime as ort; from faster_whisper import WhisperModel
        s.torch = torch; torch.hub.set_dir(WERK + "/torchhub")
        s.w = WhisperModel(glob.glob(os.environ["HF_HOME"] + "/hub/models--Systran--faster-whisper-large-v3/snapshots/*")[0], device="cuda", compute_type="int8_float16")     # zo passen er twee naast elkaar op 24 GB
        s.mos = torch.hub.load(WERK + "/torchhub/tarepan_SpeechMOS_v1.2.0", "utmos22_strong", source="local", trust_repo=True).eval().cuda()
        s.cam = ort.InferenceSession(WERK + "/campplus.onnx", providers=["CPUExecutionProvider"]); s.tiny = TinyAsr(); s.lijn = Lijn()
    def versta(s, a16):
        """-> (tekst, [[woord, begin, eind], ...], zekerheid)"""
        seg, _ = s.w.transcribe(a16, language="nl", beam_size=5, word_timestamps=True, condition_on_previous_text=False); seg = list(seg)
        return " ".join(x.text.strip() for x in seg), [[w.word.strip(), w.start, w.end] for x in seg for w in x.words], float(np.mean([x.avg_logprob for x in seg])) if seg else -9.0
    def nederlands(s, a16):
        _, _, alle = s.w.detect_language(a16); return float(dict(alle).get("nl", 0))
    def natuurlijk(s, a16):
        with s.torch.no_grad(): return float(s.mos(s.torch.tensor(a16)[None].cuda(), 16000))
    def afdruk(s, a16):
        import torchaudio
        f = torchaudio.compliance.kaldi.fbank(s.torch.tensor(a16)[None], num_mel_bins=80, dither=0, sample_frequency=16000); f = f - f.mean(0, keepdim=True)
        e = s.cam.run(None, {s.cam.get_inputs()[0].name: f[None].numpy()})[0].flatten(); return e / np.linalg.norm(e)
class TinyAsr:
    """Het oor van het spel zelf, zonder verwachte tekst: de tweede, onafhankelijke luisteraar."""
    def __init__(s):
        env = dict(os.environ); s.slot = threading.Lock(); s.n = 0; s.map = WERK + "/tinyklad"; os.makedirs(s.map, exist_ok=True)
        s.p = subprocess.Popen([os.environ.get("NODE", "node"), HIER + "/tinyasr.mjs"], stdin=subprocess.PIPE, stdout=subprocess.PIPE, text=True, env=env)
    def versta(s, a16):
        with s.slot:
            s.n += 1; p = f"{s.map}/{os.getpid()}_{id(s)}.f32"; np.asarray(a16, "<f4").tofile(p)
            s.p.stdin.write(p + "\n"); s.p.stdin.flush(); return json.loads(s.p.stdout.readline())
def naar16(w, sr=SR):
    import librosa; return librosa.resample(np.asarray(w, np.float32), orig_sr=sr, target_sr=16000)
def toonhoogte(a16):
    """(midden in Hz, spreiding in halve tonen)"""
    import librosa
    f, _, _ = librosa.pyin(a16, fmin=60, fmax=700, sr=16000, frame_length=1024, hop_length=320); f = f[np.isfinite(f)]
    return (float(np.median(f)), float(np.std(12 * np.log2(f / np.median(f))))) if len(f) > 5 else (0.0, 0.0)

# ------------------------------------------------------------------ afwerken
def knip(w, sr=SR, voor=.03, na=.12, drempel=-42, stilte=.40):
    """Haalt stilte aan het begin en eind weg en maakt een lange stilte in het midden `stilte` s. -> (geluid, functie die een tijd omrekent, afgekapt)"""
    d = sterkte(w, sr); aan = np.flatnonzero(d > drempel); a = max(0, int((aan[0] * .01 - voor) * sr)); b = min(len(w), int((aan[-1] * .01 + .01 + na) * sr))
    afgekapt = (len(w) / sr - (aan[-1] + 1) * .01) < .02 and d[-3:].max() > -30      # het geluid stopt terwijl er nog volop gepraat wordt
    gaten = [(x, y) for x, y in zip(aan[:-1], aan[1:]) if (y - x) * .01 > stilte + .08]; delen, kaart, p = [], [], a; uit = 0
    for x, y in gaten:
        m = int((x * .01 + .01 + stilte * .6) * sr); n = int((y * .01 - stilte * .4) * sr)
        delen.append(w[p:m]); kaart.append((p / sr, uit / sr)); uit += m - p; p = n
    delen.append(w[p:b]); kaart.append((p / sr, uit / sr)); r = int(.004 * sr)
    for i, x in enumerate(delen):
        x = delen[i] = np.array(x, np.float64)
        if i: x[:r] *= np.linspace(0, 1, r)
        if i < len(delen) - 1: x[-r:] *= np.linspace(1, 0, r)
    uit = np.concatenate(delen); n = int(.01 * sr); uit[:n] *= np.linspace(0, 1, n); uit[-2 * n:] *= np.linspace(1, 0, 2 * n)
    def tijd(t):
        v = [k for k in kaart if k[0] <= t] or [kaart[0]]; return min(max(0.0, t - v[-1][0] + v[-1][1]), len(uit) / sr)
    return uit, tijd, bool(afgekapt)
def luidheid(w, sr=SR):
    import pyloudnorm, warnings
    w = np.asarray(w, np.float64)
    if len(w) < 1.2 * sr: w = np.tile(w, int(np.ceil(1.2 * sr / len(w))))
    with warnings.catch_warnings(): warnings.simplefilter("ignore"); return pyloudnorm.Meter(sr).integrated_loudness(w)
def volume(w, sr=SR, doel=LUFS, piek=.80):
    """Gelijke luidheid; een te hoge piek zakt zacht even weg in plaats van de hele zin zachter te maken."""
    from scipy.ndimage import maximum_filter1d, uniform_filter1d
    w = np.asarray(w, np.float64)
    for _ in range(3):
        w = w * 10 ** ((doel - luidheid(w, sr)) / 20); m = maximum_filter1d(np.abs(w), int(.01 * sr))
        if m.max() <= piek: break
        w = w * uniform_filter1d(np.minimum(1, piek / np.maximum(m, 1e-9)), int(.008 * sr))
    return np.clip(w, -.89, .89)
def woordtijden(tekst, gehoord, duur):
    """Per woord van tekst.split(' ') [begin_ms, eind_ms]. Een niet verstaan woord krijgt zijn deel van het gat."""
    k = lambda x: re.sub(r"\W", "", norm(x)); w = tekst.split(" "); uit = [None] * len(w)
    for i, j, n in difflib.SequenceMatcher(None, [k(x) for x in w], [k(x[0]) for x in gehoord], autojunk=False).get_matching_blocks():
        for q in range(n): uit[i + q] = [1000 * gehoord[j + q][1], 1000 * gehoord[j + q][2]]
    i = 0
    while i < len(w):
        if uit[i]: i += 1; continue
        e = i
        while e < len(w) and not uit[e]: e += 1
        a, b = (uit[i - 1][1] if i else 0), (uit[e][0] if e < len(w) else 1000 * duur); b = max(a, b); st = (b - a) / (e - i)
        for q in range(i, e): uit[q] = [a + st * (q - i), a + st * (q - i + 1)]
        i = e
    v = 0
    for t in uit: t[0] = max(v, min(t[0], 1000 * duur)); t[1] = max(t[0], min(t[1], 1000 * duur)); v = t[0]
    return [[round(a), round(b)] for a, b in uit]
def ogg(w, pad, kwaliteit=0, sr=SR):
    p = subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "f32le", "-ar", str(sr), "-ac", "1", "-i", "-", "-ar", "24000", "-ac", "1", "-map_metadata", "-1", "-fflags", "+bitexact",
        "-flags:a", "+bitexact", "-c:a", "libvorbis", "-q:a", str(kwaliteit), pad], input=np.asarray(w, "<f4").tobytes(), check=True)
