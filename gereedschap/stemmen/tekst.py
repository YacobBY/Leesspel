# SPDX-License-Identifier: GPL-3.0-or-later
"""Tekst: wat hetzelfde klinkt, wat anders verstaan is, en hoe het model een zin te lezen krijgt. Alleen de standaardbibliotheek."""
import os, re, json, difflib, hashlib
HIER = os.path.dirname(os.path.abspath(__file__)); WORTEL = os.path.abspath(HIER + "/../..")
WERK = os.path.abspath(os.environ.get("STEMMEN_WERK", WORTEL + "/tmp/stemmen/werk"))
FIGUREN = json.load(open(HIER + "/figuren.json")); UITSPRAAK = json.load(open(HIER + "/uitspraak.json"))
# De naam van elke letter, zoals een juf hem zegt; de ij is in het spel ook een letter. De losse y heet "Griekse ij": zou hij ook "ij" heten, dan klonk hij net als de ij van wijn.
LETTERS = dict(a="aa", b="bee", c="see", d="dee", e="ee", f="ef", g="gee", h="haa", i="ie", j="jee", k="kaa", l="el", m="em", n="en", o="oo", p="pee", q="kuu", r="er", s="es", t="tee", u="uu", v="vee", w="wee", x="iks",
    y="Griekse ij", z="zet", ij="ij")
# Een letter met een teken erop, en de komma boven in foto's (groep 5): dezelfde namen als MET_TEKEN en ZEGT in spel/schermen/lezen/voorzeg.gd. Het zijn gewone zinnetjes, geen losse lettergreep.
TEKENS = dict(komma="Hoge komma.", e_streepje="Ee met een streepje.")

_GETAL = "nul een twee drie vier vijf zes zeven acht negen tien elf twaalf dertien veertien vijftien zestien zeventien achttien negentien twintig".split()
_TIEN = dict(zip(range(2, 10), "twintig dertig veertig vijftig zestig zeventig tachtig negentig".split()))
def _getal(n):
    """24 -> vierentwintig, 120 -> honderdtwintig: Whisper schrijft een groot getal in cijfers."""
    if n >= 100: return ("" if n < 200 else _GETAL[n // 100]) + "honderd" + (_getal(n % 100) if n % 100 else "")
    if n <= 20: return _GETAL[n]
    return (_GETAL[n % 10] + ("ën" if n % 10 in (2, 3) else "en") if n % 10 else "") + _TIEN[n // 10]
def norm(t):
    """Kleine letters, geen leestekens, getallen als woord, een spelling voor wat hetzelfde klinkt."""
    t = t.lower().replace("’", "'").replace("…", " ").replace("é", "e").replace("ë", "e").replace("è", "e")
    t = re.sub(r"\b(\d{1,3})\b", lambda m: _getal(int(m[1])).replace("ë", "e"), t)
    t = re.sub(r"\s+", " ", re.sub(r"[^\w\s]", " ", t)).strip()
    for vormen in UITSPRAAK["gelijk"]:
        v = [re.sub(r"[èé]", "e", x) for x in vormen]
        t = re.sub(r"\b(%s)\b" % "|".join(sorted(map(re.escape, v), key=len, reverse=True)), v[0], t)
    return t
def klank(t):
    """Grof hoe het klinkt: de eind-d is een t, ij = ei, au = ou, een dubbele medeklinker telt een keer."""
    t = re.sub(r"d\b|dt\b", "t", t); t = re.sub(r"b\b", "p", t).replace(" ", "")
    for a, b in (("ij", "ei"), ("auw", "ou"), ("ouw", "ou"), ("au", "ou"), ("ph", "f"), ("ck", "k"), ("cc", "k"), ("y", "ie"), ("x", "ks")): t = t.replace(a, b)
    return re.sub(r"([^aeou])\1", r"\1", re.sub(r"c(?!h)", "k", t))
def verschil(doel, gehoord, los=False):
    """Woorden die anders verstaan zijn: [(bedoeld, gehoord), ...]. Los of aan elkaar geschreven telt niet ("vlieger feest").
    Bij een los woord (`los`) weet de luisteraar de taal niet zeker en schrijft hij "KAS" voor kaas: daar telt een lange klinker als een korte."""
    a, b = norm(doel).split(), norm(gehoord).split(); uit = []
    for wat, i, j, k, m in difflib.SequenceMatcher(None, a, b, autojunk=False).get_opcodes():
        if wat != "equal": uit.append((" ".join(a[i:j]), " ".join(b[k:m])))
    if "".join(a) == "".join(b): return []
    def zelfde(x, y):
        k, l = klank(x), klank(y)
        if los or len(x.split()) != len(y.split()): k, l = [re.sub(r"([aeou])\1", r"\1", re.sub(r"([^aeou])\1", r"\1", v)) for v in (k, l)]      # "sla trappen", "slaattrappen"
        return k == l
    return [(x, y) for x, y in uit if not zelfde(x, y)]
def fouten(doel, gehoord, los=False): return sum(max(len(x.split()), len(y.split())) for x, y in verschil(doel, gehoord, los))
def spreek(tekst):
    """De tekst zoals het model hem krijgt."""
    for w, z in UITSPRAAK["woorden"].items():
        tekst = re.sub(r"(?<!\w)%s(?!\w)" % re.escape(w), lambda m: z[0].upper() + z[1:] if m[0][0].isupper() else z, tekst, flags=re.I)
    return tekst.replace("…", "...")
def lettergrepen(tekst): return sum(max(1, len(re.findall(r"aai|ooi|oei|eeu|ieu|aa|ee|oo|uu|ie|oe|eu|ui|ei|ij|ou|au|[aeiouyéèëïöü]", w))) for w in norm(tekst).split())
def kenmerk(*delen): return hashlib.sha256("\0".join(map(str, delen)).encode()).hexdigest()[:16]
