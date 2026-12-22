# SPDX-License-Identifier: GPL-3.0-or-later
"""Wat je waar hoort. Een zachte laag die bij het beeld van de plek past, een paar losse geluidjes met veel rust ertussen, en op
vijf plekken iets eigens. maak.py zet dit in spel/geluid/lijst.json; spel/kern/geluid.gd speelt het. Er is nergens muziek.

    grond      welke voetstap
    sfeer      de laag (sfeer.py)
    windstil   de laag zolang de wind in het verhaal slaapt (tot de vlag wind_terug)
    los        hieruit kiest het spel af en toe iets
    eigen      klinkt pas als je er een tijdje bent, en daarna zelden
    luw        hier hoor je de wind nooit
"""
IN_SPEL = {"sfeer": -13.0, "muziek": -10.0}         # dB bij de bestanden op; sfeer.py maakt een laag van -24 LUFS, in het spel is dat dus -37
LOS = [-39.0, -34.0]                                # LUFS over de luidste 0,12 s: niet meer dan een paar dB boven de laag
EIGEN = -33.0

def p(grond, sfeer, los, **rest): return {"grond": grond, "sfeer": sfeer, "los": los, **rest}
PLEKKEN = {
    # dorp
    "markt": p("steen", "markt", ["vogel", "vogel", "vleugels"]),
    "bakkerij": p("steen", "vuur", ["knisper", "knisper", "krak"], luw=True),
    "post": p("hout", "klok", ["papier", "krak"], eigen="buizenpost", luw=True),
    "zolder": p("hout", "binnen", ["krak", "vogel"], eigen="knikker", luw=True),
    # water
    "vijver": p("gras", "water", ["vogel", "kwaak", "plonsje"]),
    "haven": p("hout", "water", ["meeuw", "touw", "plonsje"]),
    "strand": p("zand", "zee", ["meeuw"]),
    "vuurtoren": p("hout", "zee_ver", ["meeuw"], eigen="verre_hoorn", luw=True),
    # bos
    "bosrand": p("blad", "bos", ["vogel", "vogel", "koekoek", "blaadjes"]),
    "openplek": p("gras", "beek", ["vogel", "vogel", "koekoek"]),
    "boomhut": p("hout", "bos", ["vogel", "tjilp", "krak", "blaadjes"]),
    "holleboom": p("hout", "binnen", ["vogel", "krak", "ritsel"], luw=True),
    # heuvels
    "molen": p("gras", "wind", ["vogel", "wieken"], windstil="weide", los_stil=["vogel", "tjilp"]),
    "molenbinnen": p("hout", "molen", ["krak", "vogel"], windstil="binnen", luw=True),
    "moestuin": p("gras", "weide", ["vogel", "tjilp", "blaadjes"]),
    "bijenwei": p("gras", "bijen", ["vogel", "bij"]),
    # onder en boven
    "grot": p("steen", "grot", ["druppel"], eigen="antwoord", luw=True),
    "tunnel": p("steen", "grot", ["druppel", "steen"], luw=True),
    "ruine": p("steen", "wind", ["vogel", "steen"], windstil="weide"),
    "sneeuwtop": p("sneeuw", "wind", ["poef"], windstil="sneeuw"),
    # feest en reis
    "kermis": p("gras", "kermis", ["vogel", "giechel"]),
    "station": p("steen", "trein", ["vogel", "stoom"]),
    "sterrenwacht": p("hout", "nacht", ["uil"]),
    "moeras": p("water", "moeras", ["plonsje", "bubbel"], eigen="kikkerpraat"),
}
