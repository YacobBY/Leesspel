# SPDX-License-Identifier: GPL-3.0-or-later
extends Proef
## In welke volgorde de delen van het stemmenpakket binnenkomen (het ophalen zelf is in een browser geprobeerd).

const ALLE := ["begin", "onderweg", "bakkerij", "haven", "molen"]

func test_volgorde_van_de_delen() -> void:
	var v := func(gehad: Array, plek: String, was: Array, alles := false) -> String:
		var vlaggen := {"regel1": true}
		for p: String in was: vlaggen["was:" + p] = true
		return Stemmen.volgende(ALLE, gehad, plek, vlaggen, alles)
	gelijk(Stemmen.volgende(["begin"], [], "molen", {}, true), "begin", "altijd eerst het begin")
	gelijk(v.call(["begin"], "", []), "", "op de titel is dat genoeg")
	gelijk(v.call(["begin"], "markt", ["markt"]), "", "op de eerste plek ook")
	gelijk(v.call(["begin"], "haven", ["markt", "bakkerij", "haven"]), "haven", "eerst waar het kind is")
	gelijk(v.call(["begin", "haven"], "haven", ["markt", "bakkerij", "haven"]), "onderweg", "dan wat overal kan")
	gelijk(v.call(["begin", "onderweg", "haven"], "haven", ["markt", "bakkerij", "haven"]), "bakkerij", "dan waar het al was")
	gelijk(v.call(["begin", "onderweg", "haven", "bakkerij"], "haven", ["markt", "bakkerij", "haven"]), "", "en meer niet")
	gelijk(v.call(["begin"], "", [], true), "onderweg", "een volgend bezoek haalt alles")
	gelijk(v.call(["begin", "onderweg", "bakkerij", "haven"], "", [], true), "molen", "tot het laatste")
	gelijk(v.call(ALLE, "molen", ["molen"], true), "", "en dan is het klaar")
