#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Haalt de dieropnames op, knipt er losse roepjes uit, maakt ze schoon en schrijft op waar ze vandaan komen.

    knip.py                 alles -> opname/<dier>_<k|l><nr>.flac en opname/HERKOMST.md       knip.py gans muis     alleen deze dieren
De hele opnames komen in tmp/geluid/bron/ (buiten git). Alleen CC0, publiek domein of CC BY; het script weigert iets anders.
Daarna maakt taal.py er zinnetjes van. Een roepje erbij: een regel in STUKKEN.
"""
import json, os, re, sys, urllib.parse, urllib.request
from scipy.ndimage import gaussian_filter
from klank import *

HIER = os.path.dirname(os.path.abspath(__file__)); UIT = HIER + '/opname'; KAS = os.path.join(HIER, '../../tmp/geluid/bron')
FSD = 'https://huggingface.co/datasets/Fhrozen/FSD50k/resolve/main/'          # FSD50K: opnames van Freesound, met de licentie per opname in de lijst
COMMONS = 'https://commons.wikimedia.org/wiki/Special:FilePath/'; NPS = 'https://www.nps.gov/nps-audiovideo/legacy/mp3/'
# wat niet uit FSD50K komt: naam -> (adres, titel, maker, licentie, pagina)
ANDERS = {
    'vos': (NPS + 'imr/avElement/yell-YELLMJ23200837redfox.mp3', 'Red Fox, Yellowstone Sound Library', 'NPS / Jim Peaco', 'publiek domein (Amerikaanse overheid)', 'https://www.nps.gov/yell/learn/photosmultimedia/sounds-redfox.htm'),
    'berenjong': (NPS + 'nri/avElement/nri-BearwithCubsDENA.mp3', 'Bear Cubs, Denali', 'National Park Service', 'publiek domein (Amerikaanse overheid)', 'https://www.nps.gov/subjects/sound/sounds-bearcubs.htm'),
    'toet': (COMMONS + 'Elephant voice - trumpeting.ogg', 'Elephant voice - trumpeting', 'Info-farmer (Wikimedia Commons)', 'CC0 1.0', 'https://commons.wikimedia.org/wiki/File:Elephant_voice_-_trumpeting.ogg'),
    'pinguin': (COMMONS + 'Little Penguin (Eudyptula minor).ogg', 'Little Penguin (Eudyptula minor)', 'Benchill (Wikimedia Commons)', 'CC BY 3.0', 'https://commons.wikimedia.org/wiki/File:Little_Penguin_(Eudyptula_minor).ogg'),
    'cavia': (COMMONS + 'Guinea Pig Happy.ogg', 'Guinea Pig Happy', 'The undertow (Wikimedia Commons)', 'publiek domein', 'https://commons.wikimedia.org/wiki/File:Guinea_Pig_Happy.ogg'),
    'wiek': (COMMONS + 'Guinea Pig Feeding Wheek.ogg', 'Guinea Pig Feeding Wheek', 'The undertow (Wikimedia Commons)', 'publiek domein', 'https://commons.wikimedia.org/wiki/File:Guinea_Pig_Feeding_Wheek.ogg'),
}
# groep  soort  opname  begin  eind  de toon ligt tussen (Hz)  [hoeveel geruis eraf, gewoonlijk 1.6]        k = kort, l = lang
STUKKEN = """
muis k 143125 5.74 5.84 1500 3500 0.7
muis k 143125 6.38 6.53 1500 3500 0.7
muis k 143125 6.9 7.07 1500 3500 0.7
muis k 143125 8.55 8.72 1500 3500 0.7
muis k 143125 3.94 4.04 1500 3500 0.7
muis l 143125 7.35 7.58 1500 3500 0.7
muis l 143125 7.82 8.06 1500 3500 0.7
muis l 143125 9.33 9.58 1500 3500 0.7
muis l 143125 9.78 10.0 1500 3500 0.7
hond k 146343 .06 .22 400 1000
hond k 146343 .40 .56 400 1000
hond k 146343 .70 .88 400 1000
hond k 146343 1.03 1.22 400 1000
hond k 146343 2.26 2.46 400 1000
hond k 146343 2.64 2.82 400 1000
hond l 155309 .08 .42 300 800
hond l 155309 .44 .78 300 800
hond l 396307 .14 .50 300 800
hond l 127111 .02 .42 300 900
hond l 127111 3.24 3.58 300 900
hond l 127111 5.38 5.86 300 900
hond l 118969 1.56 2.36 350 900
puppy k 85665 .15 .31 900 1800
puppy k 85665 .52 .69 900 1800
puppy k 85665 .91 1.07 900 1800
puppy k 264833 .03 .20 700 1500
puppy l 257824 .02 .44 800 1700
puppy l 257824 .64 1.10 800 1700
puppy l 257824 1.33 1.68 800 1700
puppy l 257824 1.80 2.46 800 1700
puppy l 118968 .60 1.12 400 1300
puppy l 264833 .42 .70 500 1200
vos k vos .68 .88 700 1500
vos k vos 2.38 2.56 700 1500
vos k vos 4.26 4.43 700 1500
vos k vos 7.64 7.84 700 1500
vos l vos .66 1.20 700 1500
vos l vos 2.36 2.78 700 1500
vos l vos 4.24 4.70 700 1500
vos l vos 7.62 8.18 700 1500
kitten k 220019 .03 .26 500 900
kitten k 338273 .07 .28 450 900
kitten k 367196 .42 .66 700 1200
kitten k 83834 .56 .76 900 1500
kitten l 220019 .03 .64 500 900
kitten l 338273 .07 .80 450 900
kitten l 338275 .02 .74 350 900
kitten l 367196 2.92 3.6 700 1200
kitten l 367196 1.36 2.2 700 1200
kitten l 83834 .56 1.13 900 1500
konijn k cavia .11 .30 350 900 2.2
konijn k cavia .47 .63 350 900 2.2
konijn k cavia 2.0 2.17 350 900 2.2
konijn k cavia 2.79 2.98 350 900 2.2
konijn k cavia 3.14 3.36 350 900 2.2
konijn k cavia 6.38 6.60 350 900 2.2
konijn k cavia 7.36 7.56 350 900 2.2
konijn l wiek 3.76 4.0 400 900 2.2
konijn l wiek 4.09 4.35 400 900 2.2
konijn l wiek 4.44 4.68 400 900 2.2
konijn l wiek 4.84 5.02 400 1600 2.2
konijn l wiek 5.10 5.37 400 1600 2.2
konijn l wiek 5.46 5.72 400 1600 2.2
konijn l cavia 1.03 1.4 350 900 2.2
vogel k 47605 .04 .22 1200 3200
vogel k 47609 .05 .24 1200 3200
vogel k 47603 .5 .68 1200 3200
vogel k 386864 .05 .2 1500 3200
vogel k 386865 .14 .32 1500 3200
vogel l 47605 .04 .4 1200 3200
vogel l 47603 .05 .44 1500 3200
vogel l 386864 .05 .4 1500 3200
vogel l 416529 1.63 2.0 1200 3200
leeuw k 223978 .06 .36 150 300
leeuw k 223978 7.18 7.46 150 300
leeuw k 223978 10.54 10.8 150 300
leeuw l 223978 .06 1.0 150 300
leeuw l 223978 3.98 5.0 150 300
leeuw l 223978 7.18 8.1 150 300
leeuw l 223978 11.1 12.0 150 300
leeuw l 97380 .3 1.1 250 450 2
leeuw l 97380 3.0 3.9 250 450 2
gans k 389607 1.02 1.24 400 1100
gans k 389607 3.46 3.72 400 1100
gans k 389607 6.69 6.95 400 1100
gans k 389607 8.77 9.0 400 1100
gans k 389607 11.42 11.62 400 1100
gans l 389607 .74 1.34 400 1100
gans l 389607 3.24 3.84 400 1100
gans l 389607 6.42 7.08 400 1100
gans l 389607 8.52 9.14 400 1100
gans l 204334 1.44 2.02 400 1100 2
gans l 204334 4.12 4.58 400 1100 2
gans l 204334 5.48 5.9 400 1100 2
kangoeroe k 120585 .10 .19 250 700
kangoeroe k 120585 .31 .41 250 700
kangoeroe k 120585 .70 .80 250 700
kangoeroe k 120585 1.24 1.34 250 700
kangoeroe k 120585 1.70 1.81 250 700
kangoeroe l 253649 4.04 4.3 350 700
kangoeroe l 253649 5.95 6.62 350 700
kangoeroe l 253649 6.64 7.0 350 700
kangoeroe l 253649 13.34 13.82 350 700
kangoeroe l 253649 13.9 14.26 350 700
kangoeroe l 253649 16.18 16.86 350 700
kangoeroe l 416849 1.06 1.72 150 600 0
poes k 262312 .03 .24 500 900
poes k 415107 .12 .42 350 700
poes k 398122 2.36 2.62 400 800
poes l 262312 .03 .54 500 900
poes l 262314 .05 .86 500 900
poes l 415107 .12 .84 350 700
poes l 265541 .04 .88 400 800
poes l 397661 .16 .92 450 900
poes l 398122 4.36 4.96 400 800
poes l 398122 9.42 10.0 400 800
beer k berenjong 1.72 2.08 250 600
beer k berenjong 2.44 2.78 250 600
beer k berenjong 5.34 5.66 250 600
beer l berenjong .30 1.36 250 600
beer l berenjong 3.36 3.92 250 600
beer l berenjong 2.44 2.9 250 600
beer l berenjong 5.32 6.0 250 600
schildpad k 118969 .30 .62 350 900
schildpad k 118969 1.58 1.86 350 900
schildpad k 118968 .60 .88 400 1300
schildpad l 118969 .26 1.2 350 900
schildpad l 118969 3.0 3.7 350 900
schildpad l 118968 .60 1.16 400 1300
wasbeer k 403889 .38 .55 1500 5000
wasbeer k 403889 .93 1.1 1500 5000
wasbeer k 403889 2.17 2.36 1500 5000
wasbeer k 253649 4.72 4.86 350 700
wasbeer k 253649 4.9 5.0 350 700
wasbeer l 403889 .38 .7 1500 5000
wasbeer l 403889 .93 1.28 1500 5000
wasbeer l 403889 1.5 1.88 1500 5000
wasbeer l 403889 2.17 2.58 1500 5000
wasbeer l 253649 7.05 7.36 350 700
olifant k toet .28 .52 350 700 1
olifant k 350421 .08 .4 250 800 0
olifant k 350415 4.56 4.86 350 800 0
olifant l toet .2 1.2 350 700 1
olifant l toet .3 .9 350 700 1
olifant l 350421 .08 1.14 250 800 0
olifant l 350417 .32 1.3 350 800 0
olifant l 350415 4.56 5.28 350 800 0
pinguin k 233099 .33 .56 400 1000
pinguin k 233099 .61 .84 400 700
pinguin k pinguin 8.72 9.0 350 700 1
pinguin k pinguin 12.1 12.4 350 700 1
pinguin l pinguin .80 1.9 350 700 1
pinguin l pinguin 3.3 4.8 350 700 1
pinguin l pinguin 8.70 9.7 350 700 1
pinguin l pinguin 11.98 12.8 350 700 1
pinguin l pinguin 15.45 16.3 350 700 1
pinguin l 233099 .61 .99 400 700
schildpad l 155322 .22 1.1 350 900
schaap k 200333 .28 .56 350 750
schaap k 200333 3.28 3.6 350 750
schaap k 273911 3.3 3.62 250 550
schaap l 273911 .5 1.5 250 550
schaap l 273911 3.3 4.0 250 550
schaap l 273911 5.82 6.56 250 550
schaap l 266688 7.56 8.5 250 450
schaap l 380042 .4 .88 150 350
schaap l 380042 .95 1.55 150 350
schaap l 200333 6.1 6.7 350 750
schaap l 200333 1.42 2.12 350 750
das k 128132 4.36 4.76 200 600
das k 128130 11.46 11.92 200 600
das k 128130 3.76 4.16 200 600
das k 128137 .44 .84 200 600
das k 128137 6.72 7.10 200 600
das k 128132 20.74 21.20 200 600
das l 128132 4.28 5.20 200 600
das l 128132 7.86 8.96 200 600
das l 128130 14.42 15.60 200 600
das l 128130 8.40 9.60 200 600
das l 128132 12.68 13.90 200 600
das l 128137 4.78 5.90 200 600
das l 128136 .82 1.90 200 600
knager k 143250 1.485 1.60 300 3000 1
knager k 143250 1.825 1.93 300 3000 1
knager k 143250 2.105 2.25 300 3000 1
knager k 143250 6.20 6.30 300 3000 1
knager k 143250 8.205 8.27 300 3000 1
knager k 143250 8.355 8.41 300 3000 1
knager k 143250 8.885 8.98 300 3000 1
knager k 143250 11.30 11.42 300 3000 1
tand k 143250 11.548 11.60 300 3000 1
tand k 143250 8.215 8.26 300 3000 1
uil k 398734 1.12 1.27 300 600
uil k 398734 2.37 2.56 300 600
uil k 398734 3.06 3.24 300 600
uil k 415153 3.09 3.34 500 1000
uil l 398734 1.42 1.90 300 600
uil l 398734 2.37 2.74 300 600
uil l 398734 3.06 3.40 300 600
uil l 415153 .47 1.42 600 1000
uil l 415153 3.83 5.10 600 1000
gekko k 351301 1.47 1.68 90 200
gekko k 351301 4.12 4.33 90 200
gekko k 351301 6.76 6.98 90 200
gekko l 351301 1.47 1.94 90 200
gekko l 351301 4.12 4.70 90 200
gekko l 351301 6.76 7.44 90 200
kuch k 351301 1.145 1.30 90 250
kuch k 351301 3.785 3.94 90 250
kuch k 351301 6.40 6.57 90 250
sis l 146960 1.30 2.07 300 3000 1
sis l 146961 .72 1.62 300 3000 1
sis l 146962 .16 1.14 300 3000 1
sis l 146963 .30 1.20 300 3000 1
mol k 118965 .59 .67 600 3000 1
mol k 118965 1.01 1.08 600 3000 1
mol k 118965 1.21 1.29 600 3000 1
mol k 118965 1.43 1.50 600 3000 1
mol k 118965 1.63 1.70 600 3000 1
mol k 118965 2.05 2.12 600 3000 1
mol l 181426 7.38 7.86 380 800 2.4
mol l 181426 10.00 10.50 380 800 2.4
mol l 181426 11.35 11.88 380 800 2.4
mol l 181426 13.91 14.40 380 800 2.4
mol l 181426 15.18 15.68 380 800 2.4
mol l 181426 17.80 18.25 380 800 2.4
spin l 376392 5.25 6.95 300 3000 0.6
spin l 376392 11.75 13.05 300 3000 0.6
spin l 126151 1.25 2.75 300 3000 0.8
boem k 393510 .42 .66 100 260 1
boem k 393510 .74 .98 100 260 1
boem k 393510 1.02 1.24 100 260 1
boem k 393509 .30 .54 100 260 1
boem l 393509 .16 .84 100 260 1
boem l 393510 .16 .92 100 260 1
boem l 393510 .60 1.40 100 260 1
hik k 251495 1.52 1.655 600 2600 1
hik k 251495 4.68 4.81 600 2600 1
hik k 251495 6.23 6.36 600 2600 1
hik k 251495 9.22 9.35 600 2600 1
hik l 251495 1.52 1.80 600 2600 1
hik l 251495 4.68 4.96 600 2600 1
hik l 251495 6.23 6.51 600 2600 1
hik l 251495 7.77 8.04 600 2600 1
hik l 251495 9.22 9.50 600 2600 1
piep k 162442 5.09 5.23 2200 3300 2.2
piep k 162442 5.80 5.94 2200 3300 2.2
piep k 162442 10.31 10.45 2200 3300 2.2
piep k 162442 11.14 11.28 2200 3300 2.2
piep l 162442 6.49 6.67 2200 3300 2.2
piep l 162442 7.30 7.47 2200 3300 2.2
piep l 162442 9.74 9.93 2200 3300 2.2
piep l 162442 12.34 12.53 2200 3300 2.2
zoem l 328398 .60 .92 140 250 1.6
zoem l 328398 1.19 1.60 140 250 1.6
zoem l 328398 2.18 2.56 140 250 1.6
zoem l 328398 3.04 3.36 140 250 1.6
"""

def haal(adres, pad):
    if not os.path.exists(pad):
        os.makedirs(os.path.dirname(pad), exist_ok=True); v = urllib.request.Request(urllib.parse.quote(adres, safe=':/?='), headers={'User-Agent': 'geluid-knipper/1.0'})
        b = urllib.request.urlopen(v, timeout=180).read(); open(pad + '.half', 'wb').write(b); os.replace(pad + '.half', pad)
    return pad

def lijst():
    """nummer -> wat FSD50K erover weet"""
    uit = {}
    for d in ('dev', 'eval'):
        for k, v in json.load(open(haal(FSD + 'metadata/%s_clips_info_FSD50K.json' % d, '%s/fsd_%s.json' % (KAS, d)))).items(): uit[k] = {**v, 'deel': d}
    return uit

def herkomst(naam, L):
    """(adres, pad, titel, maker, licentie, pagina)"""
    if naam in ANDERS: a = ANDERS[naam]; return a[0], '%s/%s%s' % (KAS, naam, os.path.splitext(a[0])[1]), *a[1:]
    v = L[naam]; lic = {'http://creativecommons.org/publicdomain/zero/1.0/': 'CC0 1.0', 'http://creativecommons.org/licenses/by/3.0/': 'CC BY 3.0'}[v['license']]      # KeyError = mag niet
    return FSD + 'clips/%s/%s.wav' % (v['deel'], naam), '%s/%s.wav' % (KAS, naam), v['title'], v['uploader'], lic, 'https://freesound.org/s/%s/' % naam

def beelden(x, N=1024, H=256):
    x = np.pad(x, (N, N)); w = np.hanning(N); return np.array([np.fft.rfft(x[i:i + N] * w) for i in range(0, len(x) - N + 1, H)])

def terug(S, m, N=1024, H=256):
    w = np.hanning(N); y = np.zeros(len(S) * H + N); c = np.zeros_like(y)
    for i, s in enumerate(S): y[i * H:i * H + N] += np.fft.irfft(s, N) * w; c[i * H:i * H + N] += w * w
    return (y / np.maximum(c, 1e-3))[N:N + m]

def schoon(x, hele, kracht):
    """Haalt het vaste geruis van de opname eraf: per toon wordt weggedraaid wat niet boven de stilste stukken uitkomt."""
    stil = uniform_filter1d(np.percentile(np.abs(beelden(hele[:HZ * 30])), 15, axis=0) * 1.35, 5); S = beelden(x)
    g = np.sqrt(np.clip(1 - (kracht * stil / np.maximum(np.abs(S), 1e-9)) ** 2, 0.0025, 1)); return terug(S * gaussian_filter(g, (0.8, 1.0)), len(x))

def knip(hele, a, b, laag, kracht):
    m = min(a, 0.06); x = hele[n_(a - m) if a > m else 0:n_(b + 0.06)]
    if kracht: x = schoon(x, hele, kracht)
    x = filter_(x, 'high', laag * 0.7)[n_(m) if m else 0:][:n_(b - a)].copy()
    for t in klikken(x):                 # een tikje van de microfoon: een halve milliseconde overbruggen
        i, j = max(0, n_(t) - 14), min(len(x) - 1, n_(t) + 18); x[i:j] = np.linspace(x[i], x[j], j - i)
    op, af = n_(0.006), n_(min(0.04, (b - a) * 0.3))
    x[:op] *= np.linspace(0, 1, op); x[-af:] *= 0.5 + 0.5 * np.cos(np.linspace(0, np.pi, af)); return x / np.abs(x).max() * 0.7

if __name__ == '__main__':
    L = lijst(); wil = set(sys.argv[1:]); hele, teller, regels, bronnen = {}, {}, [], {}
    os.makedirs(UIT, exist_ok=True)
    for r in STUKKEN.split('\n'):
        if not r: continue
        groep, soort, naam, a, b, laag, hoog, *k = r.split(); nr = teller[groep + soort] = teller.get(groep + soort, 0) + 1
        adres, pad, titel, maker, lic, pagina = herkomst(naam, L); assert re.match(r'CC0|CC BY \d|publiek domein', lic), lic
        bestand = '%s_%s%d' % (groep, soort, nr); regels.append('| %s | %s | %s - %s s |' % (bestand, naam, a, b)); bronnen.setdefault(naam, (titel, maker, lic, pagina, set()))[4].add(groep)
        if wil and groep not in wil: continue
        if naam not in hele: hele[naam] = lees(haal(adres, pad))
        x = knip(hele[naam], float(a), float(b), float(laag), float(k[0]) if k else 1.6)
        p = subprocess.run(['ffmpeg', '-v', 'error', '-y', '-f', 'f32le', '-ar', str(HZ), '-ac', '1', '-i', '-', '-ar', '32000', '-sample_fmt', 's16', '-map_metadata', '-1', '-fflags', '+bitexact',
            '-compression_level', '12', '%s/%s.flac' % (UIT, bestand)], input=x.astype('<f4').tobytes(), capture_output=True); assert not p.returncode, p.stderr.decode()
    goed = {r.split(' | ')[0][2:] + '.flac' for r in regels}
    for f in os.listdir(UIT):
        if f.endswith('.flac') and f not in goed: os.remove(UIT + '/' + f)
    with open(UIT + '/HERKOMST.md', 'w') as f:
        f.write('# Waar de dierengeluiden vandaan komen\n\n<!-- Gemaakt door knip.py -->\nElk roepje in deze map is uit een opname van een ander geknipt en bewerkt: geruis eraf, begin en eind afgerond, even hard gemaakt. `taal.py` speelt ze\n'
            'hoger, lager, sneller of trager af en zet ze achter elkaar. Alles is CC0, publiek domein of CC BY (naam noemen en zeggen dat het bewerkt is). FSD50K\n(Fonseca en anderen, 2020) is een verzameling opnames van freesound.org, elk met een eigen licentie.\n\nCC BY 3.0: https://creativecommons.org/licenses/by/3.0/   CC0 1.0: https://creativecommons.org/publicdomain/zero/1.0/\n\n'
            '| opname | titel | maker | licentie | gebruikt voor | bladzijde |\n|---|---|---|---|---|---|\n' + ''.join('| %s | %s | %s | %s | %s | %s |\n' % (n, t.replace('|', '/'), m, l, ', '.join(sorted(g)), p) for n, (t, m, l, p, g) in bronnen.items())
            + '\nVoor de aftiteling, wie genoemd moet worden: ' + ', '.join(sorted({m.split(' (')[0] for _, m, l, _, _ in bronnen.values() if l.startswith('CC BY')}, key=str.lower)) + '.\n\n## Welk stuk\n\n| bestand | opname | stuk |\n|---|---|---|\n' + '\n'.join(regels) + '\n')
    print('%d roepjes uit %d opnames, %.2f MB' % (len(regels), len(bronnen), sum(os.path.getsize(UIT + '/' + f) for f in goed) / 1e6))
