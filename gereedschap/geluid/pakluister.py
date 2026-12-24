#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Een latere aflevering om te horen zonder te spelen, uit de bestanden van het spel zelf.

    pakluister.py                 aflevering 2 tot en met 6 -> aflevering<nr>.ogg en .txt (wat wanneer klinkt) in tmp/luister/
    pakluister.py 3 5 [map]       alleen deze, ergens anders
"""
import json, os, sys
import plekken, taal
from klank import *

G = taal.UIT; J = lambda n: json.load(open('%s/%s.json' % (G, n))); PAKKEN = ['dal'] + ['afl%d' % q for q in range(2, 7)]
LAAG, MUZIEK = 12, 6                   # zoveel dB harder dan in het spel, anders hoor je ze zonder beeld bijna niet
T = [(J(n), open('%s/%s.bin' % (G, n), 'rb').read()) for n in ['taal'] + ['taal_' + p for p in PAKKEN if os.path.exists('%s/taal_%s.json' % (G, p))]]
E = {k: {n: w for l in ['lijst'] + ['geluid_' + p for p in PAKKEN] for n, w in J(l)[k].items()} for k in ('sfeer', 'muziek')}
GEVOEL = {'neutraal': 'gewoon', 'vraag': 'een vraag', 'schrik': 'hij schrikt', 'denkt': 'hij denkt na', 'lacht': 'hij lacht', 'slaap': 'in zijn slaap'}; MAAT = {'kort': 'kort', 'middel': 'een korte zin', 'lang': 'een lange zin'}
GEWOON = 'neutraal kort; neutraal middel; neutraal lang; blij middel; sip middel'
delen, regels, nu = [], [], [0.5]

def geluid(n): return lees('%s/%s.ogg' % (G, n))
def zeg(wie, gevoel, maat, nr=0):
    t, b = next(q for q in T if wie in q[0]['stem']); r = t['stem'][wie][gevoel][maat]; van, n = r[nr % len(r)]
    p = subprocess.run(['ffmpeg', '-v', 'error', '-i', '-', '-f', 'f32le', '-ac', '1', '-ar', str(HZ), '-'], input=b[:t['kop']] + b[van:van + n], capture_output=True); return np.frombuffer(p.stdout, '<f4').astype(float)
def tijd(t): return '%d:%04.1f' % (t // 60, t % 60)
def kop(tekst): nu[0] += 1.2; regels.extend(['', tekst])
def klinkt(x, tekst, rust=0.7): regels.append('%s  %s' % (tijd(nu[0]), tekst)); delen.append((nu[0], x)); nu[0] += len(x) / HZ + rust
def rijtje(*wat):
    """(geluid, tekst[, rust erna])"""
    for n, t, *rust in wat: klinkt(geluid(n), '%s (%s)' % (t, n), *rust)
def stem_(wie, wat):
    """'gevoel maat [de hoeveelste] [= tekst]; ...'"""
    for w in wat.split('; '):
        w, _, tekst = w.partition(' = '); g, m, *nr = w.split(); klinkt(zeg(wie, g, m, *map(int, nr)), tekst or GEVOEL.get(g, g) + (', ' + MAAT[m] if g == 'neutraal' or m != 'middel' else ''))
def reeks(namen, stap, tekst, rust=0.7):
    """Dezelfde soort geluid, elke `stap` s een."""
    x = np.zeros(n_(len(namen) * stap + 0.8)); [leg(x, geluid(n), i * stap) for i, n in enumerate(namen)]; klinkt(x, tekst, rust)
def laag(n, s, tekst, *los):
    """Een laag van een plek; los: (wanneer, geluid[, hoe hard])"""
    ronde = E['sfeer'][n]; y = geluid('sfeer/' + n); x = np.zeros(n_(s))
    for k in range(int(s / ronde) + 2): leg(x, y, k * ronde - 1.0)
    x *= 10 ** ((plekken.IN_SPEL['sfeer'] + LAAG) / 20); x[:n_(0.7)] *= np.linspace(0, 1, n_(0.7)); x[-n_(0.7):] *= np.linspace(1, 0, n_(0.7))
    for t, m, *hard in los: leg(x, geluid(m), t, *(hard or [0.4]))
    klinkt(x, tekst)
def muziek(naam, volgorde='abca', stil=None, tekst='deel a, b, c (een ademhaling) en weer a', uit=False):
    """stil: van wanneer (s) een kind vier tellen leest; de muziek gaat dan, zoals in het spel, in 0,3 s weg en komt in een seconde terug. uit: aan het eind wegzakken."""
    D = E['muziek'][naam]['duur']; x = np.zeros(n_(len(volgorde) * D + 1.5)); van = stil(D) if stil else 2 * D - 5; tot = van + 4; eind = len(volgorde) * D
    for i, d in enumerate(volgorde): leg(x, geluid('muziek/%s_%s' % (naam, d)), i * D)
    kraan = np.interp(np.arange(len(x)) / HZ, [0, van, van + 0.3, tot, tot + 1.0, eind - 1, eind + 1], [1, 1, 0, 0, 1, 1, 0 if uit else 1])
    klinkt(x * kraan * 10 ** ((plekken.IN_SPEL['muziek'] + MUZIEK) / 20), '%s. Van %s tot %s leest het kind: dan is het stil' % (tekst, tijd(nu[0] + van), tijd(nu[0] + tot)))

# ================================================================== wat er per aflevering te horen is
def aflevering2():
    def bobbel(tekst):
        regels.append('%s  %s' % (tijd(nu[0]), tekst))
        for i in range(4): delen.append((nu[0], geluid('lijn_bobbel_%d' % (i % 2 + 1)))); nu[0] += 0.45
    kop('REM, de das in de trein: laag gebrom, en aan het eind een pufje stoom'); stem_('das', GEWOON + '; vraag middel; denkt middel; schrik middel; lacht middel')
    kop('KLUIT, het konijn dat de schat zoekt: snel geknaag, en een tik van zijn tanden'); stem_('konijn@schatzoeker', 'neutraal kort; neutraal middel; neutraal lang; blij middel; blij lang; vraag middel; sip middel; schrik middel')
    kop('DE PRAATLIJN: een zin gaat langs Flap naar Rem')
    klinkt(geluid('plop'), 'de zin gaat het blikje in (plop, was er al)', 0.15); bobbel('de bobbel loopt door de draad (lijn_bobbel, om de 0,45 s)')
    klinkt(geluid('kaartje'), 'de ballon van Flap springt open (kaartje, was er al)', 0.1); klinkt(zeg('flap', 'blij', 'middel'), 'Flap maakt er iets van', 0.3); bobbel('de bobbel loopt verder')
    klinkt(geluid('lijn_aan'), 'de zin komt aan (lijn_aan)', 0.4); klinkt(zeg('das', 'neutraal', 'lang', 1), 'Rem herhaalt wat hij hoorde')
    kop('DE GROTE HOORN'); rijtje(('hoorn_hapert', 'hij is ziek: er valt een gat in de zin'), ('hoorn_zucht', 'hij zakt met een zucht recht'), ('steen_in_hoorn', 'de goede steen erin'), ('kleurgolf', 'jouw kleur rolt over het perron'))
    kop('DE BOOM EN DE TREIN')
    rijtje(('boom_til', 'Ebbe zet de boom rechtop', 0.9), ('treinfluit', 'rijden maar! Was er al', 0.1), ('rem_los', 'Rem laat na drie jaar de rem los', 0.1), ('tsjoek', 'de trein vertrekt, was er al', 0.5), ('wagon_rolt', 'de laatste wagon rolt het zijspoor op, steeds trager, tik'))
    kop('KLEINE DINGEN'); rijtje(('kwast', 'Tinus verft de naam op de wagon'), ('lampjes', 'duizend lampjes op de kermis'), ('bladvlaag', 'een vlaag tilt het blad op'))
    kop('HET WEER (hier %d dB harder dan in het spel)' % LAAG)
    laag('herfst', 15, 'herfst: wind en schuivend blad; na zes tellen een bladvlaag', (6, 'bladvlaag')); laag('regen', 13, 'regen op de bladeren, en twee keer een druppel', (5, 'druppel_1'), (8.5, 'druppel_2'))
    kop('DE STOOMWALS, aan tafel en in de ochtend (hier %d dB harder dan in het spel)' % MUZIEK); muziek('stoomwals')

def aflevering3():
    def rit():
        """Een stukje van een rit, zoals de speelvorm het doet: om de 0,8 s een stuk glijden, een bobbel, hop, de rijp op, remmen."""
        t0 = nu[0]; x = np.zeros(n_(16.5)); regel = lambda t, wat: regels.append('%s  %s' % (tijd(t0 + t), wat)); glij_ = lambda van, n, naam: [leg(x, geluid('%s_%d' % (naam, i % 2 + 1)), van + 0.8 * i) for i in range(n)]
        regel(0, 'Dot geeft een duw, de slee glijdt (slee_glij, om de 0,8 s)'); glij_(0, 5, 'slee_glij'); regel(4.2, 'een bobbel: hij blijft hangen en wiebelt (slee_hang)'); leg(x, geluid('slee_hang'), 4.2)
        regel(6.2, 'hop (slee_hop), met de belletjes (sleebel)'); leg(x, geluid('slee_hop'), 6.2); leg(x, geluid('sleebel'), 6.25, 0.8); glij_(6.7, 3, 'slee_glij'); regel(9.1, 'over de rijp: droger en hoger (slee_rijp)'); glij_(9.1, 4, 'slee_rijp')
        regel(12.1, 'twee borden: hij staat stil (slee_rem)'); leg(x, geluid('slee_rem'), 12.1); regel(14.2, 'een bord is gelezen (kaartje, was er al), en verder'); leg(x, geluid('kaartje'), 14.2); glij_(14.7, 1, 'slee_glij'); delen.append((t0, x)); nu[0] += 17
    kop('DOT, het schaap op de berg: laag en rustig geblaat, en haar naalden tikken na'); stem_('dot', 'neutraal kort; neutraal middel; neutraal middel 1 = nog een; neutraal lang; blij middel; sip middel; vraag middel; schrik middel = zij schrikt')
    klinkt(zeg('schaap', 'neutraal', 'middel'), 'ter vergelijking: haar zus Wolle'); klinkt(zeg('dot', 'neutraal', 'lang', 1), 'en Dot zegt iets terug')
    kop('DE MOLENAAR, een witte poes: korte rollende roepjes, gespin eronder, en soms een nies van het meel')
    stem_('poes@molenaar', 'neutraal kort; neutraal middel; neutraal lang = gewoon, een lange zin, met een nies; neutraal lang 1 = nog een, zonder; blij middel; vraag middel; schrik middel = hij schrikt: hatsjoe'); klinkt(zeg('dommel', 'neutraal', 'middel'), 'ter vergelijking: Soes, ook een poes')
    kop('DE SLEE'); rit()
    kop('KRUL EN HET IJS'); rijtje(('brul', 'Krul brult in zijn kasteel'), ('brul_ver', 'boven op de berg: de brul komt aanrollen'), ('ijs_kraak', 'het ijs barst en springt van het bord'), ('ijs_smelt', 'of: het hete brood op het ijs'))
    kop('KLEINE DINGEN'); rijtje(('afwas', 'Krul wast honderd borden, en breekt er een'), ('draak_lacht', 'de draak lacht in zijn slaap; plop, een bloem'), ('mus_land', 'een mus landt op je hoofd'))
    kop('HET SLOT'); rijtje(('sneeuwkudde', 'de sneeuw stuift naar buiten, als een kudde schapen'), ('ovenzucht', 'de oven zucht van geluk'), ('poollicht', 'het licht danst boven de berg'))
    kop('EEN PAK SNEEUW IN HUIS (hier %d dB harder dan in het spel)' % LAAG); laag('binnensneeuw', 14, 'gedempt, en soms valt er een hoopje op hout (binnensneeuw)')
    kop('SLEEBELLEN, op de lange slee en in de ochtend (hier %d dB harder dan in het spel)' % MUZIEK); muziek('sleebellen')

def aflevering4():
    kop('TUUR, de uil: een traag oehoe dat in een gaap eindigt'); stem_('uil@sterrenkijker', 'neutraal kort; neutraal middel; neutraal middel 1; neutraal lang; blij middel; sip middel; slaap middel')
    kop('DE DRAAK: zacht gesis, en een kuchje'); stem_('draak', 'neutraal kort; neutraal middel; neutraal lang; blij middel; blij lang; sip middel; vraag middel; schrik middel')
    kop('HET KLEINTJE slaapt: gesnuffel, en een tikje tegen zijn helm'); stem_('mol', 'slaap kort; slaap middel; slaap middel 1; slaap lang')
    kop('DE SLAPERS'); rijtje(('neurie_1', 'een slaper neuriet voor een hindernis', 0.3), ('neurie_2', 'nog eens'), ('sloef_1', 'zijn sloffen in de sneeuw', 0.1), ('sloef_2', 'nog twee stappen'), ('graaf_weg', 'het kleintje zakt in de grond'))
    kop('DE KIJKER'); rijtje(('wiel_val', 'het tandwiel valt: kloink'), ('kijker_draai', 'de kijker draait omhoog en klikt vast'), ('ster_schuif', 'de sterren schuifelen op hun plek'))
    kop('HET SLOT'); rijtje(('gloed_1', 'regel 1 is gelezen', 0.5), ('gloed_2', 'regel 2', 0.5), ('gloed_3', 'regel 3', 0.5), ('gloed_4', 'regel 4', 1.2), ('klop_lucht', 'er klopt iemand op de lucht', 1.0), ('zon_binnen', 'de zon stapt binnen'))
    kop('DE DRAAK BLAAST'); rijtje(('blaas_bloem', 'een zucht warme lucht, en er gaat een bloem van licht open'))
    kop('HET BEGIN'); rijtje(('piep_piep_bons', 'je bed rolt weg, in je slaap', 1.0), ('uil_landt', 'Tuur landt in de spleet'))
    kop('HET VELD'); rijtje(('snurk_ver', 'de grote poten', 0.6), ('gans_ver', 'de streep en de platte poten', 0.6), ('tik_ver', 'de kleine pootjes'))
    kop('VERDER'); rijtje(('koepel_draait', 'de koepel draait een stuk'), ('helm_past', 'de deuk past in de hap', 0.6), ('zaal_wakker', 'de hele zaal wordt wakker', 0.6), ('doek_open', 'het doek gaat open', 0.4), *[('lantaarn_%d' % i, 'lantaarn %d' % i, 0.05) for i in range(1, 8)], ('pootjes', 'de zaal klapt'))
    for n, w in (('slaapzaal', 'de markt slaapt'), ('sneeuwnacht', 'het veld'), ('molen_snurkt', 'de molen'), ('ochtend', 'de halte van de zon')): kop('%s (hier %d dB harder dan in het spel)' % (n.upper(), LAAG)); laag(n, 10, w)

def aflevering5():
    def noten(wijs, stap, r=None):
        """Een rij noten (l, m, h), elke `stap` s een, of met r zo ongelijk als een kind leest."""
        x = np.zeros(n_(len(wijs) * stap * 1.3 + 1)); t = 0.0
        for q in wijs: leg(x, geluid('noot_' + q), t); t += stap * (r.uniform(0.75, 1.3) if r else 1)
        return x[:n_(t + 0.6)]
    kop('BOEM, de grote groene kikker: laag, rond en traag'); stem_('boem', GEWOON + '; vraag middel; denkt middel')
    kop('HIK, de oranje kikker: korte stootjes die omhoog schieten'); stem_('hik', GEWOON + '; vraag middel; lacht middel')
    kop('PIEP, de kleine blauwe kikker: hoog en helder'); stem_('piep', GEWOON + '; vraag middel; schrik middel = zij schrikt'); klinkt(zeg('komma', 'neutraal', 'middel'), 'ter vergelijking: Komma')
    kop('DE IMKER, een bruine poes: zacht gespin, en na elke zin vliegt er een bij langs'); stem_('poes@imker', GEWOON)
    kop('HET KOOR'); rijtje(*[(n, t, 0.5) for n, t in (('noot_l', 'de noot van Boem'), ('noot_m', 'de noot van Hik'), ('noot_h', 'de noot van Piep'), ('lelie_tik', 'een lelie een stand verder'), ('pff', 'Piep laat lucht los en zakt een stap'))])
    klinkt(noten('lllll', 0.6), 'Boem zingt "Jam met heel veel brood" na: vijf woorden, vijf kwaken'); klinkt(noten('mmmmmmm', 0.28), 'Hik zingt "Mag ik nu al, mag ik nu?" na, veel te snel')
    klinkt(noten('lhmhl', 0.45), 'het gewone wijsje (lhmhl)'); klinkt(noten('hmmlh', 0.45), 'een ander wijsje (hmmlh)')
    klinkt(noten(('lhmhl' * 3)[:13], 0.62, toeval('kind')), 'het regenrijm: bij elk gekleurd woord een noot, zo ongelijk als een kind leest. Er is geen muziek onder', 0.4)
    x = np.zeros(n_(15)); leg(x, geluid('muziek/koor_a') * 10 ** (plekken.IN_SPEL['muziek'] / 20), 0); leg(x, noten('lhmhl', 0.6), 0.9)
    klinkt(x, 'het laatste woord is gelezen: de muziek begint en het koor zingt het wijsje nog een keer (alles zo hard als in het spel)')
    kop('DE BRIEF VOOR S'); rijtje(('bus_boert', 'de brievenbus boert een natte brief uit; op 1,25 s ligt hij op de stoep'), ('gat_echo', 'diep in het gat zegt iemand je laatste woord na'))
    kop('DE MUTS VAN DE THEEPOT'); rijtje(('wol_zoef', 'Flap rent, en de draad zoeft, en zoeft, en zoeft'), ('pot_niest', 'of: de veer. Ha, ha, tsjoe, en het deksel rinkelt'))
    kop('REGEN'); rijtje(('eerste_drup', 'tik, een drup. Tik, nog een. Dan alles tegelijk'), ('koord_klik_1', 'klik: de wereld is uit', 1.3), ('koord_klik_2', 'klik: hij is weer aan'))
    kop('KLEINE DINGEN'); rijtje(('brief_land_1', 'een brief landt als een vogel'), ('sop_bruist', 'de pan van Knol schuimt over'), ('raket_weg', 'de raket sist, gaat, en is een streep licht'))
    kop('KOOR, de muziek (hier %d dB harder dan in het spel)' % MUZIEK); muziek('koor')

def aflevering6():
    kop('DE LAMP: Stoer onder de kap, gedempt; na elke zin een tikje tegen zijn helm'); stem_('mol@lamp', 'neutraal lang = "Ik ben een lamp" (zo lang ongeveer); neutraal kort = een woord; neutraal kort 1 = een woord; neutraal kort 2 = een woord; schrik middel = hij schrikt: rood')
    kop('STOER zonder kap: gesnuffel, kort en stellig')
    stem_('mol@wakker', 'neutraal kort; neutraal middel; neutraal middel 1; neutraal lang; blij kort = blij: zijn naam; blij middel; blij lang; vraag middel; denkt middel; sip middel; sip lang; schrik middel; lacht middel')
    kop('DE WOORDSTENEN'); klinkt(geluid('steen'), 'een steen in een vakje (steen, was er al)'); klinkt(geluid('st_leg'), 'Stoer legt een steen (st_leg)'); klinkt(geluid('st_leg'), 'en nog een')
    reeks(['st_letter_%d' % i for i in range(1, 6)], 0.7, 'hij legt de vijf letters van zijn naam (st_letter_1 tot _5, om de 0,7 s)')
    kop('DE TUNNEL'); reeks(['lampje_%d' % i for i in range(1, 13)], 0.42, 'het snoer: bij elk woord een lampje (lampje_1 tot _12)'); rijtje(('lichtjes', 'alle beestjes steken hun lichtje aan'))
    kop('HET HOL'); laag('hol', 20, 'de laag: bijna stil, een drup, en heel ver de markt (hier %d dB harder dan in het spel); na twaalf tellen tikt Stoer op zijn helm' % LAAG, (12, 'helm_tik_1', 0.7))
    rijtje(('helm_tik_2', 'het tikje van Stoer, met wat aarde'), ('sleutel_past', 'het slot van de doos gaat na jaren open'), ('kap_valt', 'de lampenkap glijdt van hem af'))
    kop('VIER UUR, EN DE NACHT'); rijtje(('zwerm', 'de zak springt open en alle woorden vliegen naar huis'), ('wind_ligt', 'het slaaprijm is uit: de wind gaat liggen'))
    kop('HET FEEST, het stuk dat er al was (hier %d dB harder dan in het spel)' % MUZIEK); muziek('feest', E['muziek']['feest']['delen'][:2], lambda D: D - 4, 'de eerste twee delen', uit=True)

if __name__ == '__main__':
    a = sys.argv[1:]; doel = next((q for q in a if not q.isdigit()), os.path.join(taal.HIER, '../../tmp/luister')); os.makedirs(doel, exist_ok=True)
    for nr in [int(q) for q in a if q.isdigit()] or range(2, 7):
        delen.clear(); regels.clear(); nu[0] = 0.5; globals()['aflevering%d' % nr](); x = np.zeros(n_(nu[0] + 0.5)); naam = '%s/aflevering%d' % (doel, nr)
        for t, y in delen: leg(x, y, t)
        schrijf(naam + '.ogg', begrens(x, 0.8), 32000, 4)
        with open(naam + '.txt', 'w') as f: f.write('Het geluid van aflevering %d, uit de bestanden van het spel zelf (gemaakt door gereedschap/geluid/pakluister.py).\n%s\n' % (nr, '\n'.join(regels)))
        print('aflevering%d.ogg: %.0f s' % (nr, len(x) / HZ))
