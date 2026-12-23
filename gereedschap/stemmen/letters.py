# SPDX-License-Identifier: GPL-3.0-or-later
"""De namen van de letters, zoals een juf ze zegt: voor het spellen van een woord (haa, ee, tee: het).
Welke namen dat zijn staat in tekst.py (LETTERS).
Zo'n losse lettergreep schrijft geen luisteraar vast op, en het spraakmodel leest hem graag op zijn Engels ("Dee" wordt die, "Kuu" wordt koe). Daarom zegt het model eerst een Nederlands woord met die klank ("Deur.
Dee."), en hoeft een luisteraar niets op te schrijven: hij kiest welke van de 27 namen het is (`Kiezer`), of een van de woorden waar het ook op kan lijken (ANDERS). maak.py maakt ze (maak_letters), keur.py luistert
het bestand zelf nog eens na."""
import os, subprocess, numpy as np, soundfile as sf
from tekst import HIER, WERK, WORTEL, FIGUREN, LETTERS as NAMEN, klank, norm
from ritme import sterkte
# Hoe het model de naam te lezen krijgt (om de beurt), en met welke woorden ervoor. "É", "vé" en "pé" helpen niet: die gaan naar de ij.
LEES = {l: [n] for l, n in NAMEN.items()} | dict(a=["aa", "ah"], b=["bee", "bé"], c=["cee", "sé", "see"], d=["dé", "dee"], f=["ef", "eff"], g=["gee", "gé"], h=["haa", "hah"], i=["ie", "i"], j=["jee", "jé"], k=["kaa", "ka"],
    m=["em", "emm"], n=["en", "enn"], o=["oo", "oh"], q=["kü", "kuu", "ku"], t=["té", "tee"], u=["uu", "u", "ü"], w=["wee", "wé"], ij=["ij", "IJ"])
VOOR = {l: w.split() for l, w in dict(a="aap maan", b="beer boom", c="soep citroen", d="deur dak", e="eend been", f="feest fiets", g="geel goud", h="haas hand", i="iets fiets", j="jas juf", k="kaas kat", l="lam bel", m="maan melk", n="neus noot",
    o="oor boot", p="pen pop", q="kuur muur", r="roos rat", s="sok soep", t="tak teen", u="uur muur", v="vis veer", w="weg water", x="zes heks", y="ijs wijn", z="zon zak", ij="ijs wijn").items()}
# Hoe een luisteraar hem opschrijft. Geen losse A en E: die leest hij ook als de Engelse, en dan is de A een ee en de E een ie.
SCHRIJF = {l: [n[0].upper() + n[1:], l.upper()] for l, n in NAMEN.items()} | dict(a=["Aa", "Ah"], b=["Bee", "Bé", "B"], c=["See", "Cee", "C"], d=["Dee", "Dé", "D"], e=["Ee", "É", "Eh"], g=["Gee", "Gé", "G"], h=["Haa", "Ha", "H"], j=["Jee", "Jé", "J"],
    k=["Kaa", "Ka", "K"], o=["Oo", "Oh", "O"], p=["Pee", "Pé", "P"], q=["Kuu", "Ku", "Q"], t=["Tee", "Thee", "T"], u=["Uu", "Uh", "U"], w=["Wee", "Wé", "W"], x=["Iks", "X"], y=["Griekse ij", "Griekse Y"], ij=["IJ", "Ij", "Ei"])
KLINKT = {l: [n.lower()] for l, n in NAMEN.items()} | dict(a=["aa", "a"], c=["see", "cee", "se"], e=["ee", "e", "é"], h=["haa", "ha"], i=["ie", "i"], k=["kaa", "ka"], m=["em", "ém"], n=["en", "én"], o=["oo", "o"], q=["kuu", "ku", "q"], u=["uu", "u"], x=["iks", "ix"],
    y=["griekse ij", "griekse ei"], ij=["ij", "ei"])
# De klinker van de naam (niet bij de o: daar liggen de rijmwoorden te ver uit elkaar), en woorden uit het spel met diezelfde klinker achteraan, door dezelfde stem en al goed bevonden.
KLINKER = {l: k for k, w in dict(aa="a h k", ee="b c d e g j p t v w", ie="i", uu="q u", ij="ij").items() for l in w.split()}
RIJM = {k: w.split() for k, w in dict(aa="ja na sla ga ha", ee="zee mee nee twee thee wee", ie="wie die zie drie", oo="zo stro", oe="hoe toe moe doe", uu="nu duw", ij="bij wij zij blij hij mij").items()}
ANDERS = "zee twee nee mee koe oe ja zie hij eu die sjee wie we is in".split()
def zacht(d):
    """{wat: log-kans} -> {wat: kans}, samen 1."""
    x = np.array(list(d.values()), float); x = np.exp(x - x.max()); return dict(zip(d, (x / x.sum()).tolist()))
def hoogte(a16):
    """Toonhoogte in Hz van zo'n kort stukje, uit de luide helft."""
    import librosa
    f = librosa.yin(np.asarray(a16, np.float32), fmin=130, fmax=520, sr=16000, frame_length=640, hop_length=160); d = sterkte(a16, 16000)[:len(f)]; return float(np.median(f[:len(d)][d > -12]))
class Klinkers:
    """Is de klinker van de naam de goede? Meet hoe ver hij af ligt van die in de rijmwoorden (klankkleur per 10 ms, tegen elkaar gelegd). Dat ziet wat de andere oren laten lopen: een ee die naar ij gaat, een dee die
    op zijn Engels die wordt. Zijn de woorden er nog niet, dan zegt hij niets."""
    def __init__(s, m=None):
        m = m or (WERK + "/rijm" if os.path.isdir(WERK + "/rijm") else WORTEL + "/spel/verhaal/aflevering1/stemmen/woord"); s.rijm = {}
        for k, w in RIJM.items():
            for p in [f"{m}/{x}.ogg" for x in w]:
                if os.path.exists(p): s.rijm.setdefault(k, []).append(s.beeld(np.frombuffer(subprocess.run(["ffmpeg", "-v", "error", "-i", p, "-f", "f32le", "-ar", "16000", "-ac", "1", "-"], capture_output=True, check=True).stdout, "<f4"), .35))
    def beeld(s, a16, na):
        """De klankkleur van het geluid vanaf deel `na`: zo telt de medeklinker vooraan niet mee."""
        import librosa
        a = np.asarray(a16, np.float32); m = librosa.feature.mfcc(y=a, sr=16000, n_mfcc=14, n_fft=480, hop_length=160, fmin=80, fmax=6000, n_mels=32)[1:]; e = librosa.feature.rms(y=a, frame_length=480, hop_length=160)[0]
        aan = np.flatnonzero(e > e.max() * .12); m = m[:, aan[0]:aan[-1] + 1]; return m[:, int(m.shape[1] * na):]
    def __call__(s, l, a16):
        """{klinker: afstand}, de dichtste eerst; leeg als de naam niet op een klinker eindigt."""
        if l not in KLINKER or KLINKER[l] not in s.rijm: return {}
        import librosa
        b = s.beeld(a16, 0 if NAMEN[l] == KLINKER[l] else .35); d = {}
        for k, r in s.rijm.items(): D = [(lambda q: q[0][-1, -1] / len(q[1]))(librosa.sequence.dtw(b, x)) for x in r]; d[k] = round(float(np.mean(sorted(D)[:2])), 1)
        return dict(sorted(d.items(), key=lambda q: q[1]))
def punt(l, q, duur, hz):
    """Hoe goed past deze poging in de rij? Zeker verstaan gaat voor mooi, en wie veel langer, korter, hoger of lager is dan het midden van alle letters (`duur`, `hz`) valt op als ze achter elkaar klinken."""
    k = q.get("klinker"); ver = min((v for x, v in k.items() if x != KLINKER[l]), default=99) - k[KLINKER[l]] if k else 15          # hoe ver de naaste andere klinker weg is
    return min(ver, 15) / 10 + q["mos"] - 5 * (1 - q["whisper"]) + .8 * q["klanken"] - .3 * q["klank"] - .6 * q.get("tiny", 0) - (0 if l == "y" else 8 * max(0, abs(q["duur"] - duur) - .05)) - .3 * max(0, abs(12 * np.log2(q["hoogte"] / hz)) - 1.5)
class Kiezer:
    """Drie oren. Whisper hoort eerst het anker (dezelfde stem, een Nederlandse zin die hij al kent) en dan de letter, en zegt hoe goed elke naam past: zo luistert hij Nederlands. De letterluisteraar van ritme.py
    kijkt alleen naar de klanken, en is bij zoiets korts minder zeker. tinyasr schrijft vrij op wat het hoort."""
    def __init__(s, M):
        from faster_whisper.tokenizer import Tokenizer; from stem import SR, naar16, knip, volume
        t = Tokenizer(M.w.hf_tokenizer, True, task="transcribe", language="nl"); w, _ = sf.read(HIER + "/ankers/komma.flac", dtype="float32"); s.M = M; s.anker = naar16(knip(volume(w))[0]).astype(np.float32)
        s.rij = {l: [t.encode(" " + v + ".") for v in w] for l, w in (SCHRIJF | {w: [w[0].upper() + w[1:]] for w in ANDERS}).items()}; s.start = list(t.sot_sequence) + [t.no_timestamps] + t.encode(" " + FIGUREN["komma"]["anker"])
    def whisper(s, a16):
        f = s.M.w.feature_extractor(np.concatenate([s.anker, np.zeros(6400, np.float32), a16]))[:, :3000]; enc = s.M.w.encode(np.pad(f, ((0, 0), (0, 3000 - f.shape[1]))))
        return zacht({l: max(float(np.log(np.maximum(s.M.w.model.align(enc, s.start, [t], 100)[0].text_token_probs[:len(t)], 1e-9)).sum()) for t in R) for l, R in s.rij.items()})
    def klanken(s, a16):
        """Alle manieren om deze letters in dit geluid te horen, samen (CTC)."""
        L = s.M.lijn; x = (a16 - a16.mean()) / (a16.std() + 1e-7)
        with L.torch.no_grad(): e = L.m(L.torch.tensor(x)[None].to(L.ap, L.m.dtype)).logits[0].float().log_softmax(-1).cpu()
        def kans(n):
            d = [L.v["|"] if c == " " else L.v[c] for c in n]
            return -float(L.torch.nn.functional.ctc_loss(e[:, None], L.torch.tensor([d]), [len(e)], [len(d)], blank=L.m.config.pad_token_id, reduction="sum"))
        return zacht({l: max(map(kans, n)) for l, n in (KLINKT | {w: [w] for w in ANDERS}).items()})
    def tiny(s, a16):
        """(letter of None, wat hij opschreef)"""
        t = s.M.tiny.versta(stil(a16)); g = norm(t); return next((l for l in NAMEN if g == l or g and klank(g) in [klank(v) for v in KLINKT[l]]), None), t
    def __call__(s, a16): a = stil(a16); return dict(whisper=s.whisper(a), klanken=s.klanken(a))
def stil(a16): return np.concatenate([np.zeros(6400, np.float32), np.asarray(a16, np.float32), np.zeros(8000, np.float32)])
